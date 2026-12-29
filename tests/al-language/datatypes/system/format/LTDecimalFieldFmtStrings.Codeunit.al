// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 95082; self-contained codeunit 95083
// Probe: observed on a BC 28.5 service tier (standalone app); every literal asserted below is what it produced.
// Facts: Format(Row.Field, Length, FormatString) of Decimal fields with DecimalPlaces 0:2, 2:5, 0:5, 2:2, 0:0 and with AutoFormatType 1, 2 (no
// expression) and 10 ('<Precision,3:3><Standard Format,0>'). A field formats like a Decimal variable that holds the value rounded to the field's
// most decimal places, except: <Decimals> without a width and the standard formats show at least the fewest places; a negative value that rounds to
// zero keeps its minus in <Sign> and the standard formats; <Decimals,N> keeps its own width and Length applies to the padded text.
// Format of a FieldRef and of FieldRef.Value formats the value as it is stored, not rounded.
// Each row lists the results for 1234.5678, -0.5, 12, 0.001, 0, -1234.5, 0.005, 999.995, 1234567.891, 99999.999999 and -0.001, separated by '|'.
// A lone <Standard Format,0|1|9>, in any spelling and with a Length, follows the same rule; on BC 27 too, except on an AutoFormatType 1 field, which
// formats like the stored value there (observed on BC 27.5 and 28.5).
// Not measured: BC 29 (the corpus CI runs it); strings other than the lone standard formats on an AutoFormatType field on BC 27 (R6901DecimalFieldFormat shows that BC 27 formats an AutoFormatType 1 field with a format string differently, so
// that test is compiled for BC 28 and later only); the text of the error that a rejected format string raises; <Sign><Standard Format,1>.
// BC versions: 27, 28, 29

table 95082 "LT Dec Field Fmt Str Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; D02; Decimal) { DecimalPlaces = 0 : 2; }
        field(3; D25; Decimal) { DecimalPlaces = 2 : 5; }
        field(4; D05; Decimal) { DecimalPlaces = 0 : 5; }
        field(5; D22; Decimal) { DecimalPlaces = 2 : 2; }
        field(6; D00; Decimal) { DecimalPlaces = 0 : 0; }
        field(7; AFX; Decimal)
        {
            AutoFormatType = 10;
            AutoFormatExpression = '<Precision,3:3><Standard Format,0>';
        }
        field(8; AF1; Decimal) { AutoFormatType = 1; }
        field(9; AF2; Decimal) { AutoFormatType = 2; }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 95083 "LT Dec Field Fmt Strings"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ReporterString_FieldFormatsValueRoundedToMostPlaces()
    var
        Fmt: Text;
    begin
        Fmt := '<Sign><Integer><Decimals,3><Comma,.>';
        Observer.Observe('variable', VariableRow(0, Fmt));
        Observer.Observe('0:2', FieldRow(2, 0, Fmt));
        Observer.Observe('2:5', FieldRow(3, 0, Fmt));
        Observer.Observe('2:2', FieldRow(5, 0, Fmt));
        Observer.Observe('0:5', FieldRow(4, 0, Fmt));
        Observer.Observe('0:0', FieldRow(6, 0, Fmt));
        Observer.Expect('variable', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|99999***|-0***');
        Observer.Expect('0:2', '1234.57|-0.50|12.00|0.00|0.00|-1234.50|0.01|1000.00|1234567.89|100000.00|-0.00');
        Observer.Expect('2:5', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|100000.00|-0***');
        Observer.Expect('2:2', '1234.57|-0.50|12.00|0.00|0.00|-1234.50|0.01|1000.00|1234567.89|100000.00|-0.00');
        Observer.Expect('0:5', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|100000.00|-0***');
        Observer.Expect('0:0', '1235.00|-1.00|12.00|0.00|0.00|-1235.00|0.00|1000.00|1234568.00|100000.00|-0.00');
        Observer.Verify();
    end;

    [Test]
    procedure VariableHoldingTheRoundedValue_FormatsLikeTheField()
    var
        Fmt: Text;
    begin
        // The last value rounds to zero: the field keeps the minus, the rounded variable has none.
        Fmt := '<Sign><Integer><Decimals,3><Comma,.>';
        Observer.Observe('0:2 width', RoundedRow(0.01, 0, Fmt));
        Observer.Observe('0:5 width', RoundedRow(0.00001, 0, Fmt));
        Observer.Observe('0:0 width', RoundedRow(1, 0, Fmt));
        Fmt := '<Sign><Integer><Decimals><Comma,.>';
        Observer.Observe('0:2 plain', RoundedRow(0.01, 0, Fmt));
        Observer.Observe('0:0 plain', RoundedRow(1, 0, Fmt));
        Observer.Expect('0:2 width', '1234.57|-0.50|12.00|0.00|0.00|-1234.50|0.01|1000.00|1234567.89|100000.00|0.00');
        Observer.Expect('0:5 width', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|100000.00|-0***');
        Observer.Expect('0:0 width', '1235.00|-1.00|12.00|0.00|0.00|-1235.00|0.00|1000.00|1234568.00|100000.00|0.00');
        Observer.Expect('0:2 plain', '1234.57|-0.5|12|0|0|-1234.5|0.01|1000|1234567.89|100000|0');
        Observer.Expect('0:0 plain', '1235|-1|12|0|0|-1235|0|1000|1234568|100000|0');
        Observer.Verify();
    end;

    [Test]
    procedure DecimalsWithoutWidth_ShowsAtLeastTheFewestPlaces()
    var
        Fmt: Text;
    begin
        Fmt := '<Sign><Integer><Decimals><Comma,.>';
        Observer.Observe('0:2', FieldRow(2, 0, Fmt));
        Observer.Observe('2:5', FieldRow(3, 0, Fmt));
        Observer.Observe('2:2', FieldRow(5, 0, Fmt));
        Observer.Observe('0:0', FieldRow(6, 0, Fmt));
        Observer.Observe('decimals only 2:5', FieldRow(3, 0, '<Decimals><Comma,.>'));
        Observer.Observe('decimals only 2:2', FieldRow(5, 0, '<Decimals><Comma,.>'));
        Observer.Observe('no sign 2:5', FieldRow(3, 0, '<Integer><Comma,.><Decimals>'));
        Observer.Observe('width 0 2:5', FieldRow(3, 0, '<Integer><Decimals,0>'));
        Observer.Expect('0:2', '1234.57|-0.5|12|0|0|-1234.5|0.01|1000|1234567.89|100000|-0');
        Observer.Expect('2:5', '1234.5678|-0.50|12.00|0.001|0.00|-1234.50|0.005|999.995|1234567.891|100000.00|-0.001');
        Observer.Expect('2:2', '1234.57|-0.50|12.00|0.00|0.00|-1234.50|0.01|1000.00|1234567.89|100000.00|-0.00');
        Observer.Expect('0:0', '1235|-1|12|0|0|-1235|0|1000|1234568|100000|-0');
        Observer.Expect('decimals only 2:5', '.5678|.50|.00|.001|.00|.50|.005|.995|.891|.00|.001');
        Observer.Expect('decimals only 2:2', '.57|.50|.00|.00|.00|.50|.01|.00|.89|.00|.00');
        Observer.Expect('no sign 2:5', '1234.5678|0.50|12.00|0.001|0.00|1234.50|0.005|999.995|1234567.891|100000.00|0.001');
        Observer.Expect('width 0 2:5', '1234.5678|0.50|12.00|0.001|0.00|1234.50|0.005|999.995|1234567.891|100000.00|0.001');
        Observer.Verify();
    end;

    [Test]
    procedure DecimalsWithWidth_KeepsItsOwnWidth()
    begin
        Observer.Observe('1 0:2', FieldRow(2, 0, '<Sign><Integer><Decimals,1>'));
        Observer.Observe('1 2:2', FieldRow(5, 0, '<Sign><Integer><Decimals,1>'));
        Observer.Observe('2 0:2', FieldRow(2, 0, '<Sign><Integer><Decimals,2>'));
        Observer.Observe('2 2:5', FieldRow(3, 0, '<Sign><Integer><Decimals,2>'));
        Observer.Observe('4 2:5', FieldRow(3, 0, '<Sign><Integer><Decimals,4>'));
        Observer.Observe('4 2:2', FieldRow(5, 0, '<Sign><Integer><Decimals,4>'));
        Observer.Observe('6 0:2', FieldRow(2, 0, '<Decimals,6>'));
        Observer.Observe('6 2:5', FieldRow(3, 0, '<Decimals,6>'));
        Observer.Expect('1 0:2', '1234*|-0*|12.|0.|0.|-1234*|0*|1000.|1234567*|100000.|-0.');
        Observer.Expect('1 2:2', '1234*|-0*|12.|0.|0.|-1234*|0*|1000.|1234567*|100000.|-0.');
        Observer.Expect('2 0:2', '1234**|-0.5|12.0|0.0|0.0|-1234.5|0**|1000.0|1234567**|100000.0|-0.0');
        Observer.Expect('2 2:5', '1234**|-0.5|12.0|0**|0.0|-1234.5|0**|999**|1234567**|100000.0|-0**');
        Observer.Expect('4 2:5', '1234****|-0.500|12.000|0.001|0.000|-1234.500|0.005|999.995|1234567.891|100000.000|-0.001');
        Observer.Expect('4 2:2', '1234.570|-0.500|12.000|0.000|0.000|-1234.500|0.010|1000.000|1234567.890|100000.000|-0.000');
        Observer.Expect('6 0:2', '.57000|.50000|.00000|.00000|.00000|.50000|.01000|.00000|.89000|.00000|.00000');
        Observer.Expect('6 2:5', '.56780|.50000|.00000|.00100|.00000|.50000|.00500|.99500|.89100|.00000|.00100');
        Observer.Verify();
    end;

    [Test]
    procedure StandardFormats0And1And9_ShowAtLeastTheFewestPlaces()
    begin
        Observer.Observe('0 0:2', FieldRow(2, 0, '<Standard Format,0>'));
        Observer.Observe('0 2:5', FieldRow(3, 0, '<Standard Format,0>'));
        Observer.Observe('1 0:2', FieldRow(2, 0, '<Standard Format,1>'));
        Observer.Observe('1 2:5', FieldRow(3, 0, '<Standard Format,1>'));
        Observer.Observe('9 0:2', FieldRow(2, 0, '<Standard Format,9>'));
        Observer.Observe('9 2:5', FieldRow(3, 0, '<Standard Format,9>'));
        Observer.Observe('9 comma 0:2', FieldRow(2, 0, '<Standard Format,9><Comma,.>'));
        Observer.Observe('9 comma 2:5', FieldRow(3, 0, '<Standard Format,9><Comma,.>'));
        Observer.Observe('1 comma 0:2', FieldRow(2, 0, '<Standard Format,1><Comma,.>'));
        Observer.Observe('1 comma 2:5', FieldRow(3, 0, '<Standard Format,1><Comma,.>'));
        Observer.Observe('0 comma 0:2', FieldRow(2, 0, '<Standard Format,0><Comma,.>'));
        Observer.Observe('0 comma 2:5', FieldRow(3, 0, '<Standard Format,0><Comma,.>'));
        Observer.Expect('0 0:2', '1,234.57|-0.5|12|0|0|-1,234.5|0.01|1,000|1,234,567.89|100,000|-0');
        Observer.Expect('0 2:5', '1,234.5678|-0.50|12.00|0.001|0.00|-1,234.50|0.005|999.995|1,234,567.891|100,000.00|-0.001');
        Observer.Expect('1 0:2', '1234.57|-0.5|12|0|0|-1234.5|0.01|1000|1234567.89|100000|-0');
        Observer.Expect('1 2:5', '1234.5678|-0.50|12.00|0.001|0.00|-1234.50|0.005|999.995|1234567.891|100000.00|-0.001');
        Observer.Expect('9 0:2', '1234.57|-0.5|12|0|0|-1234.5|0.01|1000|1234567.89|100000|-0');
        Observer.Expect('9 2:5', '1234.5678|-0.50|12.00|0.001|0.00|-1234.50|0.005|999.995|1234567.891|100000.00|-0.001');
        Observer.Expect('9 comma 0:2', '1234.57|-0.5|12|0|0|-1234.5|0.01|1000|1234567.89|100000|-0');
        Observer.Expect('9 comma 2:5', '1234.5678|-0.50|12.00|0.001|0.00|-1234.50|0.005|999.995|1234567.891|100000.00|-0.001');
        Observer.Expect('1 comma 0:2', '1234.57|-0.5|12|0|0|-1234.5|0.01|1000|1234567.89|100000|-0');
        Observer.Expect('1 comma 2:5', '1234.5678|-0.50|12.00|0.001|0.00|-1234.50|0.005|999.995|1234567.891|100000.00|-0.001');
        Observer.Expect('0 comma 0:2', '1,234.57|-0.5|12|0|0|-1,234.5|0.01|1,000|1,234,567.89|100,000|-0');
        Observer.Expect('0 comma 2:5', '1,234.5678|-0.50|12.00|0.001|0.00|-1,234.50|0.005|999.995|1,234,567.891|100,000.00|-0.001');
        Observer.Verify();
    end;

    [Test]
    procedure StandardFormats2And3And4_ShowAtLeastTheFewestPlaces()
    begin
        Observer.Observe('3 0:2', FieldRow(2, 0, '<Standard Format,3>'));
        Observer.Observe('3 2:5', FieldRow(3, 0, '<Standard Format,3>'));
        Observer.Observe('3 2:2', FieldRow(5, 0, '<Standard Format,3>'));
        Observer.Observe('3 comma 0:2', FieldRow(2, 0, '<Standard Format,3><Comma,.>'));
        Observer.Observe('3 comma 2:5', FieldRow(3, 0, '<Standard Format,3><Comma,.>'));
        Observer.Observe('4 0:2', FieldRow(2, 0, '<Standard Format,4>'));
        Observer.Observe('4 2:5', FieldRow(3, 0, '<Standard Format,4>'));
        Observer.Observe('2 comma 0:2', FieldRow(2, 0, '<Standard Format,2><Comma,.>'));
        Observer.Observe('2 comma 2:5', FieldRow(3, 0, '<Standard Format,2><Comma,.>'));
        Observer.Expect('3 0:2', '1,234.57 |0.5-|12 |0 |0 |1,234.5-|0.01 |1,000 |1,234,567.89 |100,000 |0-');
        Observer.Expect('3 2:5', '1,234.5678 |0.50-|12.00 |0.001 |0.00 |1,234.50-|0.005 |999.995 |1,234,567.891 |100,000.00 |0.001-');
        Observer.Expect('3 2:2', '1,234.57 |0.50-|12.00 |0.00 |0.00 |1,234.50-|0.01 |1,000.00 |1,234,567.89 |100,000.00 |0.00-');
        Observer.Expect('3 comma 0:2', '1,234.57 |0.5-|12 |0 |0 |1,234.5-|0.01 |1,000 |1,234,567.89 |100,000 |0-');
        Observer.Expect('3 comma 2:5', '1,234.5678 |0.50-|12.00 |0.001 |0.00 |1,234.50-|0.005 |999.995 |1,234,567.891 |100,000.00 |0.001-');
        Observer.Expect('4 0:2', '1234.57 |0.5-|12 |0 |0 |1234.5-|0.01 |1000 |1234567.89 |100000 |0-');
        Observer.Expect('4 2:5', '1234.5678 |0.50-|12.00 |0.001 |0.00 |1234.50-|0.005 |999.995 |1234567.891 |100000.00 |0.001-');
        Observer.Expect('2 comma 0:2', '1234.57|-0.5|12|0|0|-1234.5|0.01|1000|1234567.89|100000|-0');
        Observer.Expect('2 comma 2:5', '1234.5678|-0.50|12.00|0.001|0.00|-1234.50|0.005|999.995|1234567.891|100000.00|-0.001');
        Observer.Verify();
    end;

    [Test]
    procedure CommaAndThousandsSeparators_OnAField()
    begin
        Observer.Observe('comma', FieldRow(3, 0, '<Sign><Integer><Decimals><Comma,,>'));
        Observer.Observe('comma width', FieldRow(3, 0, '<Sign><Integer><Decimals,3><Comma,,>'));
        Observer.Observe('semicolon', FieldRow(3, 0, '<Sign><Integer><Decimals><Comma,;>'));
        Observer.Observe('thousand width', FieldRow(3, 0, '<Sign><Integer Thousand><Decimals,3><Comma,.>'));
        Observer.Observe('1000 character', FieldRow(3, 0, '<1000Character,.><Integer Thousand><Decimals>'));
        Observer.Observe('thousand width 2', FieldRow(3, 0, '<Sign><Integer Thousand><Comma,.><Decimals,2>'));
        Observer.Expect('comma', '1234,5678|-0,50|12,00|0,001|0,00|-1234,50|0,005|999,995|1234567,891|100000,00|-0,001');
        Observer.Expect('comma width', '1234***|-0,50|12,00|0***|0,00|-1234,50|0***|999***|1234567***|100000,00|-0***');
        Observer.Expect('semicolon', '1234;5678|-0;50|12;00|0;001|0;00|-1234;50|0;005|999;995|1234567;891|100000;00|-0;001');
        Observer.Expect('thousand width', '1,234***|-0.50|12.00|0***|0.00|-1,234.50|0***|999***|1,234,567***|100,000.00|-0***');
        Observer.Expect('1000 character', '1,234.5678|0.50|12.00|0.001|0.00|1,234.50|0.005|999.995|1,234,567.891|100,000.00|0.001');
        Observer.Expect('thousand width 2', '1,234**|-0.5|12.0|0**|0.0|-1,234.5|0**|999**|1,234,567**|100,000.0|-0**');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerWidthsAndFillers_OnAField()
    var
        Fmt: Text;
    begin
        Fmt := '<Integer,10><Comma,.><Decimals,3>';
        Observer.Observe('width 0:2', FieldRow(2, 0, Fmt));
        Observer.Observe('width 2:5', FieldRow(3, 0, Fmt));
        Fmt := '<Integer,8><Filler Character,0><Comma,.><Decimals,2>';
        Observer.Observe('filler 0:2', FieldRow(2, 0, Fmt));
        Observer.Observe('filler 2:5', FieldRow(3, 0, Fmt));
        Fmt := '<Filler Char,0><Integer,6><Decimal,3>';
        Observer.Observe('overflow 0:2', FieldRow(2, 0, Fmt));
        Observer.Observe('overflow 2:5', FieldRow(3, 0, Fmt));
        Fmt := '<Int,4><Decimals>';
        Observer.Observe('int 0:2', FieldRow(2, 0, Fmt));
        Observer.Observe('int 2:5', FieldRow(3, 0, Fmt));
        Observer.Expect('width 0:2', '      1234.57|         0.50|        12.00|         0.00|         0.00|      1234.50|         0.01|      1000.00|   1234567.89|    100000.00|         0.00');
        Observer.Expect('width 2:5', '      1234***|         0.50|        12.00|         0***|         0.00|      1234.50|         0***|       999***|   1234567***|    100000.00|         0***');
        Observer.Expect('filler 0:2', '00001234**|00000000.5|00000012.0|00000000.0|00000000.0|00001234.5|00000000**|00001000.0|01234567**|00100000.0|00000000.0');
        Observer.Expect('filler 2:5', '00001234**|00000000.5|00000012.0|00000000**|00000000.0|00001234.5|00000000**|00000999**|01234567**|00100000.0|00000000**');
        Observer.Expect('overflow 0:2', '  1234.57|     0.50|    12.00|     0.00|     0.00|  1234.50|     0.01|  1000.00|******.89|100000.00|     0.00');
        Observer.Expect('overflow 2:5', '  1234***|     0.50|    12.00|     0***|     0.00|  1234.50|     0***|   999***|*********|100000.00|     0***');
        Observer.Expect('int 0:2', '1234.57|   0.5|  12|   0|   0|1234.5|   0.01|1000|****.89|****|   0');
        Observer.Expect('int 2:5', '1234.5678|   0.50|  12.00|   0.001|   0.00|1234.50|   0.005| 999.995|****.891|****.00|   0.001');
        Observer.Verify();
    end;

    [Test]
    procedure LiteralTextCurrencyAndSignWidth_OnAField()
    begin
        Observer.Observe('around std 0:2', FieldRow(2, 0, 'x<Standard Format,0>y'));
        Observer.Observe('around std 2:5', FieldRow(3, 0, 'x<Standard Format,0>y'));
        Observer.Observe('around codes 0:2', FieldRow(2, 0, 'Qty <Sign><Integer><Decimals> pcs'));
        Observer.Observe('around codes 2:5', FieldRow(3, 0, 'Qty <Sign><Integer><Decimals> pcs'));
        Observer.Observe('currency 0:2', FieldRow(2, 0, '<C,GBP><Sign><Integer><Decimals>'));
        Observer.Observe('currency 2:5', FieldRow(3, 0, '<C,GBP><Sign><Integer><Decimals>'));
        Observer.Observe('sign width 0:2', FieldRow(2, 0, '<Sign,2><Integer><Decimals>'));
        Observer.Observe('sign width 2:5', FieldRow(3, 0, '<Sign,2><Integer><Decimals>'));
        Observer.Expect('around std 0:2', 'x1,234.57y|x-0.5y|x12y|x0y|x0y|x-1,234.5y|x0.01y|x1,000y|x1,234,567.89y|x100,000y|x-0y');
        Observer.Expect('around std 2:5', 'x1,234.5678y|x-0.50y|x12.00y|x0.001y|x0.00y|x-1,234.50y|x0.005y|x999.995y|x1,234,567.891y|x100,000.00y|x-0.001y');
        Observer.Expect('around codes 0:2', 'Qty 1234.57 pc|  Qty -0.5 pcs|    Qty 12 pcs|     Qty 0 pcs|     Qty 0 pcs|Qty -1234.5 pc|  Qty 0.01 pcs|  Qty 1000 pcs|Qty 1234567.89|Qty 100000 pcs|    Qty -0 pcs');
        Observer.Expect('around codes 2:5', 'Qty 1234.5678 | Qty -0.50 pcs| Qty 12.00 pcs| Qty 0.001 pcs|  Qty 0.00 pcs|Qty -1234.50 p| Qty 0.005 pcs|Qty 999.995 pc|Qty 1234567.89|Qty 100000.00 |Qty -0.001 pcs');
        Observer.Expect('currency 0:2', '1234.57|-0.5|12|0|0|-1234.5|0.01|1000|1234567.89|100000|-0');
        Observer.Expect('currency 2:5', '1234.5678|-0.50|12.00|0.001|0.00|-1234.50|0.005|999.995|1234567.891|100000.00|-0.001');
        Observer.Expect('sign width 0:2', '  1234.57| -0.5|  12|  0|  0| -1234.5|  0.01|  1000|  1234567.89|  100000| -0');
        Observer.Expect('sign width 2:5', '  1234.5678| -0.50|  12.00|  0.001|  0.00| -1234.50|  0.005|  999.995|  1234567.891|  100000.00| -0.001');
        Observer.Verify();
    end;

    [Test]
    procedure Length_AppliesToTheTextWithTheFewestPlaces()
    var
        Fmt: Text;
    begin
        Fmt := '<Sign><Integer><Decimals,3><Comma,.>';
        Observer.Observe('20 0:2', FieldRow(2, 20, Fmt));
        Observer.Observe('20 2:5', FieldRow(3, 20, Fmt));
        Observer.Observe('20 2:2', FieldRow(5, 20, Fmt));
        Fmt := '<Sign><Integer><Decimals><Comma,.>';
        Observer.Observe('6 0:2', FieldRow(2, 6, Fmt));
        Observer.Observe('6 2:5', FieldRow(3, 6, Fmt));
        Observer.Observe('6 2:2', FieldRow(5, 6, Fmt));
        Fmt := '<Sign><Integer><Decimals>';
        Observer.Observe('14 0:2', FieldRow(2, 14, Fmt));
        Observer.Observe('14 2:5', FieldRow(3, 14, Fmt));
        Observer.Observe('14 2:2', FieldRow(5, 14, Fmt));
        Observer.Expect('20 0:2', '             1234.57|               -0.50|               12.00|                0.00|                0.00|            -1234.50|                0.01|             1000.00|          1234567.89|           100000.00|               -0.00');
        Observer.Expect('20 2:5', '             1234***|               -0.50|               12.00|                0***|                0.00|            -1234.50|                0***|              999***|          1234567***|           100000.00|               -0***');
        Observer.Expect('20 2:2', '             1234.57|               -0.50|               12.00|                0.00|                0.00|            -1234.50|                0.01|             1000.00|          1234567.89|           100000.00|               -0.00');
        Observer.Expect('6 0:2', '1234.5|  -0.5|    12|     0|     0|-1234.|  0.01|  1000|123456|100000|    -0');
        Observer.Expect('6 2:5', '1234.5| -0.50| 12.00| 0.001|  0.00|-1234.| 0.005|999.99|123456|100000|-0.001');
        Observer.Expect('6 2:2', '1234.5| -0.50| 12.00|  0.00|  0.00|-1234.|  0.01|1000.0|123456|100000| -0.00');
        Observer.Expect('14 0:2', '       1234.57|          -0.5|            12|             0|             0|       -1234.5|          0.01|          1000|    1234567.89|        100000|            -0');
        Observer.Expect('14 2:5', '     1234.5678|         -0.50|         12.00|         0.001|          0.00|      -1234.50|         0.005|       999.995|   1234567.891|     100000.00|        -0.001');
        Observer.Expect('14 2:2', '       1234.57|         -0.50|         12.00|          0.00|          0.00|      -1234.50|          0.01|       1000.00|    1234567.89|     100000.00|         -0.00');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefAndFieldRefValue_AreNotRounded()
    var
        Fmt: Text;
    begin
        Fmt := '<Sign><Integer><Decimals,3><Comma,.>';
        Observer.Observe('width ref 0:2', FieldRefRow(2, Fmt));
        Observer.Observe('width ref 2:5', FieldRefRow(3, Fmt));
        Observer.Observe('width value 0:2', FieldRefValueRow(2, Fmt));
        Observer.Observe('width value 2:5', FieldRefValueRow(3, Fmt));
        Fmt := '<Standard Format,0>';
        Observer.Observe('std ref 0:2', FieldRefRow(2, Fmt));
        Observer.Observe('std ref 2:5', FieldRefRow(3, Fmt));
        Observer.Observe('std value 0:2', FieldRefValueRow(2, Fmt));
        Observer.Observe('std value 2:5', FieldRefValueRow(3, Fmt));
        Observer.Expect('width ref 0:2', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|99999***|-0***');
        Observer.Expect('width ref 2:5', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|99999***|-0***');
        Observer.Expect('width value 0:2', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|99999***|-0***');
        Observer.Expect('width value 2:5', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|99999***|-0***');
        Observer.Expect('std ref 0:2', '1,234.5678|-0.5|12|0.001|0|-1,234.5|0.005|999.995|1,234,567.891|99,999.999999|-0.001');
        Observer.Expect('std ref 2:5', '1,234.5678|-0.5|12|0.001|0|-1,234.5|0.005|999.995|1,234,567.891|99,999.999999|-0.001');
        Observer.Expect('std value 0:2', '1,234.5678|-0.5|12|0.001|0|-1,234.5|0.005|999.995|1,234,567.891|99,999.999999|-0.001');
        Observer.Expect('std value 2:5', '1,234.5678|-0.5|12|0.001|0|-1,234.5|0.005|999.995|1,234,567.891|99,999.999999|-0.001');
        Observer.Verify();
    end;

    [Test]
    procedure RejectedFormatString_IsRejectedForAFieldToo()
    var
        Rec: Record "LT Dec Field Fmt Str Row";
        V: Decimal;
        Result: Text;
    begin
        V := 1234.5678;
        asserterror Result := Format(V, 0, '<Text,12>');
        SetValue(Rec, 2, V);
        asserterror Result := Format(Rec.D02, 0, '<Text,12>');
        SetValue(Rec, 3, V);
        asserterror Result := Format(Rec.D25, 0, '<Text,12>');
        SetValue(Rec, 5, V);
        asserterror Result := Format(Rec.D22, 0, '<Text,12>');
    end;

#if BC28PLUS
    [Test]
    procedure AutoFormatTypeFields_FollowTheSameRule()
    var
        Fmt: Text;
    begin
        // AFX is AutoFormatType 10 with an expression (3 places), AF1 is AutoFormatType 1, AF2 is AutoFormatType 2 without an expression.
        Fmt := '<Sign><Integer><Decimals,3><Comma,.>';
        Observer.Observe('width AFX', FieldRow(7, 0, Fmt));
        Observer.Observe('width AF1', FieldRow(8, 0, Fmt));
        Observer.Observe('width AF2', FieldRow(9, 0, Fmt));
        Fmt := '<Sign><Integer><Decimals><Comma,.>';
        Observer.Observe('plain AFX', FieldRow(7, 0, Fmt));
        Observer.Observe('plain AF1', FieldRow(8, 0, Fmt));
        Observer.Observe('plain AF2', FieldRow(9, 0, Fmt));
        Fmt := '<Sign><Integer><Decimals,2>';
        Observer.Observe('two AFX', FieldRow(7, 0, Fmt));
        Observer.Observe('two AF1', FieldRow(8, 0, Fmt));
        Observer.Observe('two AF2', FieldRow(9, 0, Fmt));
        Fmt := '<Sign,2><Integer><Decimals>';
        Observer.Observe('sign AFX', FieldRow(7, 0, Fmt));
        Observer.Observe('sign AF1', FieldRow(8, 0, Fmt));
        Observer.Observe('sign AF2', FieldRow(9, 0, Fmt));
        Observer.Expect('width AFX', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|100000.00|-0***');
        Observer.Expect('width AF1', '1234.57|-0.50|12.00|0.00|0.00|-1234.50|0.01|1000.00|1234567.89|100000.00|-0.00');
        Observer.Expect('width AF2', '1234***|-0.50|12.00|0***|0.00|-1234.50|0***|999***|1234567***|100000.00|-0***');
        Observer.Expect('plain AFX', '1234.568|-0.500|12.000|0.001|0.000|-1234.500|0.005|999.995|1234567.891|100000.000|-0.001');
        Observer.Expect('plain AF1', '1234.57|-0.50|12.00|0.00|0.00|-1234.50|0.01|1000.00|1234567.89|100000.00|-0.00');
        Observer.Expect('plain AF2', '1234.5678|-0.50|12.00|0.001|0.00|-1234.50|0.005|999.995|1234567.891|100000.00|-0.001');
        Observer.Expect('two AFX', '1234**|-0.5|12.0|0**|0.0|-1234.5|0**|999**|1234567**|100000.0|-0**');
        Observer.Expect('two AF1', '1234**|-0.5|12.0|0.0|0.0|-1234.5|0**|1000.0|1234567**|100000.0|-0.0');
        Observer.Expect('two AF2', '1234**|-0.5|12.0|0**|0.0|-1234.5|0**|999**|1234567**|100000.0|-0**');
        Observer.Expect('sign AFX', '  1234.568| -0.500|  12.000|  0.001|  0.000| -1234.500|  0.005|  999.995|  1234567.891|  100000.000| -0.001');
        Observer.Expect('sign AF1', '  1234.57| -0.50|  12.00|  0.00|  0.00| -1234.50|  0.01|  1000.00|  1234567.89|  100000.00| -0.00');
        Observer.Expect('sign AF2', '  1234.5678| -0.50|  12.00|  0.001|  0.00| -1234.50|  0.005|  999.995|  1234567.891|  100000.00| -0.001');
        Observer.Verify();
    end;
#endif

    // The tests below list the results for 1234.5678, -0.5, -1234.5, -0.000001, -0.001, 12 and 0. The arguments of LoneRows are the texts of the
    // fields D02, D25 (AutoFormatType 2 gives the same texts), AFX, AF1 and of a FieldRef. A Length of 20 pads each text on the left, -20 adds nothing.
    [Test]
    procedure LoneStandardFormat0_InAnySpelling_TakesTheFewestPlaces()
    var
        D02, D25, AFX, AF1, Stored : Text;
    begin
        D02 := '1,234.57|-0.5|-1,234.5|-0|-0|12|0';
        D25 := '1,234.5678|-0.50|-1,234.50|-0.00|-0.001|12.00|0.00';
        AFX := '1,234.568|-0.500|-1,234.500|-0.000|-0.001|12.000|0.000';
        AF1 := '1,234.57|-0.50|-1,234.50|-0.00|-0.00|12.00|0.00';
        Stored := '1,234.5678|-0.5|-1,234.5|-0.000001|-0.001|12|0';
        LoneRows('0', 0, '<Standard Format,0>', D02, D25, AFX, AF1, Stored);
        LoneRows('-20', -20, '<Standard Format,0>', D02, D25, AFX, AF1, Stored);
        LoneRows('lower', 0, '<standard format,0>', D02, D25, AFX, AF1, Stored);
        LoneRows('20', 20, '<Standard Format,0>', Pad(D02), Pad(D25), Pad(AFX), Pad(AF1), Pad(Stored));
        LoneRows('lower 20', 20, '<standard format,0>', Pad(D02), Pad(D25), Pad(AFX), Pad(AF1), Pad(Stored));
        Observer.Verify();
    end;

    [Test]
    procedure LoneStandardFormats1And9_InAnySpelling_TakeTheFewestPlaces()
    var
        D02, D25, AFX, AF1, Stored : Text;
    begin
        D02 := '1234.57|-0.5|-1234.5|-0|-0|12|0';
        D25 := '1234.5678|-0.50|-1234.50|-0.00|-0.001|12.00|0.00';
        AFX := '1234.568|-0.500|-1234.500|-0.000|-0.001|12.000|0.000';
        AF1 := '1234.57|-0.50|-1234.50|-0.00|-0.00|12.00|0.00';
        Stored := '1234.5678|-0.5|-1234.5|-0.000001|-0.001|12|0';
        LoneRows('1', 0, '<Standard Format,1>', D02, D25, AFX, AF1, Stored);
        LoneRows('9', 0, '<Standard Format,9>', D02, D25, AFX, AF1, Stored);
        LoneRows('upper 9', 0, '<STANDARD FORMAT,9>', D02, D25, AFX, AF1, Stored);
        LoneRows('9 -20', -20, '<Standard Format,9>', D02, D25, AFX, AF1, Stored);
        LoneRows('1 20', 20, '<Standard Format,1>', Pad(D02), Pad(D25), Pad(AFX), Pad(AF1), Pad(Stored));
        LoneRows('9 20', 20, '<Standard Format,9>', Pad(D02), Pad(D25), Pad(AFX), Pad(AF1), Pad(Stored));
        LoneRows('mixed 1 20', 20, '<Standard format,1>', Pad(D02), Pad(D25), Pad(AFX), Pad(AF1), Pad(Stored));
        Observer.Verify();
    end;

    [Test]
    procedure LoneStandardFormats_ALengthShorterThanTheTextCutsIt()
    var
        D25: Text;
    begin
        D25 := '1,23|-0.5|-1,2|-0.0|-0.0|12.0|0.00';
        LoneRows('0', 4, '<Standard Format,0>', '1,23|-0.5|-1,2|  -0|  -0|  12|   0', D25, D25, D25, '1,23|-0.5|-1,2|-0.0|-0.0|  12|   0');
        D25 := '1234|-0.5|-123|-0.0|-0.0|12.0|0.00';
        LoneRows('1', 4, '<Standard Format,1>', '1234|-0.5|-123|  -0|  -0|  12|   0', D25, D25, D25, '1234|-0.5|-123|-0.0|-0.0|  12|   0');
        LoneRows('9', 4, '<Standard Format,9>', '1234|-0.5|-123|  -0|  -0|  12|   0', D25, D25, D25, '1234|-0.5|-123|-0.0|-0.0|  12|   0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOfAnAutoFormatField_IsNotRounded()
    begin
        RefRows('width', '<Sign><Integer><Decimals,3><Comma,.>', '1234***|-0.50|-1234.50|-0***|-0***|12.00|0.00');
        RefRows('std', '<Standard Format,0>', '1,234.5678|-0.5|-1,234.5|-0.000001|-0.001|12|0');
        RefRows('plain', '<Sign><Integer><Decimals>', '1234.5678|-0.5|-1234.5|-0.000001|-0.001|12|0');
        Observer.Verify();
    end;

    // Each row lists the texts for 1234.5 and -1234.5. A Length of -20 adds nothing.
    [Test]
    procedure LoneStandardFormats_OnATwoPlaceAndANoPlaceField_PadAndCut()
    begin
        PairRows('<Standard Format,0>', '1,234.50|-1,234.50', '1,235|-1,235', '1,23|-1,2', '1,23|-1,2');
        PairRows('<standard format,0>', '1,234.50|-1,234.50', '1,235|-1,235', '1,23|-1,2', '1,23|-1,2');
        PairRows('<Standard Format,1>', '1234.50|-1234.50', '1235|-1235', '1234|-123', '1235|-123');
        PairRows('<Standard Format,9>', '1234.50|-1234.50', '1235|-1235', '1234|-123', '1235|-123');
        PairRows('<STANDARD FORMAT,9>', '1234.50|-1234.50', '1235|-1235', '1234|-123', '1235|-123');
        Observer.Verify();
    end;

    local procedure PairRows(Fmt: Text; D22: Text; D00: Text; CutD22: Text; CutD00: Text)
    begin
        PairRow(Fmt + ' 2:2', 5, 0, Fmt, D22);
        PairRow(Fmt + ' 0:0', 6, 0, Fmt, D00);
        PairRow(Fmt + ' 2:2 -20', 5, -20, Fmt, D22);
        PairRow(Fmt + ' 0:0 -20', 6, -20, Fmt, D00);
        PairRow(Fmt + ' 2:2 20', 5, 20, Fmt, Pad(D22));
        PairRow(Fmt + ' 0:0 20', 6, 20, Fmt, Pad(D00));
        PairRow(Fmt + ' 2:2 4', 5, 4, Fmt, CutD22);
        PairRow(Fmt + ' 0:0 4', 6, 4, Fmt, CutD00);
    end;

    local procedure PairRow(Tag: Text; FieldNo: Integer; Len: Integer; Fmt: Text; Expected: Text)
    var
        Rec: Record "LT Dec Field Fmt Str Row";
        Result: Text;
        V: Decimal;
        I: Integer;
    begin
        for I := 1 to 2 do begin
            V := 1234.5;
            if I = 2 then
                V := -V;
            SetValue(Rec, FieldNo, V);
            if I > 1 then
                Result += '|';
            if FieldNo = 5 then
                Result += Format(Rec.D22, Len, Fmt)
            else
                Result += Format(Rec.D00, Len, Fmt);
        end;
        Observer.Observe(Tag, Result);
        Observer.Expect(Tag, Expected);
    end;

    local procedure LoneRows(Tag: Text; Len: Integer; Fmt: Text; D02: Text; D25: Text; AFX: Text; AF1: Text; Stored: Text)
    begin
        Observer.Observe(Tag + ' 0:2', SevenRow(2, 0, Len, Fmt));
        Observer.Observe(Tag + ' 2:5', SevenRow(3, 0, Len, Fmt));
        Observer.Observe(Tag + ' AFX', SevenRow(7, 0, Len, Fmt));
        Observer.Observe(Tag + ' AF1', SevenRow(8, 0, Len, Fmt));
        Observer.Observe(Tag + ' AF2', SevenRow(9, 0, Len, Fmt));
        Observer.Observe(Tag + ' ref 2:5', SevenRow(3, 1, Len, Fmt));
        Observer.Observe(Tag + ' ref AF2', SevenRow(9, 1, Len, Fmt));
        Observer.Expect(Tag + ' 0:2', D02);
        Observer.Expect(Tag + ' 2:5', D25);
        Observer.Expect(Tag + ' AFX', AFX);
#if BC28PLUS
        Observer.Expect(Tag + ' AF1', AF1);
#else
        // On BC 27 an AutoFormatType 1 field formats like the stored value.
        Observer.Expect(Tag + ' AF1', Stored);
#endif
        Observer.Expect(Tag + ' AF2', D25);
        Observer.Expect(Tag + ' ref 2:5', Stored);
        Observer.Expect(Tag + ' ref AF2', Stored);
    end;

    local procedure RefRows(Tag: Text; Fmt: Text; Expected: Text)
    var
        FieldNo: Integer;
    begin
        for FieldNo := 7 to 9 do begin
            Observer.Observe(Tag + ' ref ' + Format(FieldNo), SevenRow(FieldNo, 1, 0, Fmt));
            Observer.Observe(Tag + ' value ' + Format(FieldNo), SevenRow(FieldNo, 2, 0, Fmt));
            Observer.Expect(Tag + ' ref ' + Format(FieldNo), Expected);
            Observer.Expect(Tag + ' value ' + Format(FieldNo), Expected);
        end;
    end;

    local procedure Pad(Row: Text) Result: Text
    var
        Cell: Text;
    begin
        foreach Cell in Row.Split('|') do
            Result += '|' + PadStr('', 20 - StrLen(Cell)) + Cell;
        Result := CopyStr(Result, 2);
    end;

    // Source: 0 the field, 1 a FieldRef, 2 FieldRef.Value.
    local procedure SevenRow(FieldNo: Integer; Source: Integer; Len: Integer; Fmt: Text) Result: Text
    var
        Rec: Record "LT Dec Field Fmt Str Row";
        RecRef: RecordRef;
        FRef: FieldRef;
        V: Decimal;
        I: Integer;
    begin
        for I := 1 to 7 do begin
            case I of
                1:
                    V := 1234.5678;
                2:
                    V := -0.5;
                3:
                    V := -1234.5;
                4:
                    V := -0.000001;
                5:
                    V := -0.001;
                6:
                    V := 12;
                7:
                    V := 0;
            end;
            SetValue(Rec, FieldNo, V);
            RecRef.GetTable(Rec);
            FRef := RecRef.Field(FieldNo);
            if I > 1 then
                Result += '|';
            case Source of
                1:
                    Result += Format(FRef, Len, Fmt);
                2:
                    Result += Format(FRef.Value, Len, Fmt);
                else
                    case FieldNo of
                        2:
                            Result += Format(Rec.D02, Len, Fmt);
                        3:
                            Result += Format(Rec.D25, Len, Fmt);
                        7:
                            Result += Format(Rec.AFX, Len, Fmt);
                        8:
                            Result += Format(Rec.AF1, Len, Fmt);
                        9:
                            Result += Format(Rec.AF2, Len, Fmt);
                    end;
            end;
        end;
    end;

    local procedure Values(var List: List of [Decimal])
    begin
        List.Add(1234.5678);
        List.Add(-0.5);
        List.Add(12);
        List.Add(0.001);
        List.Add(0);
        List.Add(-1234.5);
        List.Add(0.005);
        List.Add(999.995);
        List.Add(1234567.891);
        List.Add(99999.999999);
        List.Add(-0.001);
    end;

    local procedure VariableRow(Len: Integer; Fmt: Text) Result: Text
    var
        List: List of [Decimal];
        V: Decimal;
        I: Integer;
    begin
        Values(List);
        for I := 1 to List.Count() do begin
            V := List.Get(I);
            if I > 1 then
                Result += '|';
            Result += Format(V, Len, Fmt);
        end;
    end;

    local procedure RoundedRow(Step: Decimal; Len: Integer; Fmt: Text) Result: Text
    var
        List: List of [Decimal];
        V: Decimal;
        I: Integer;
    begin
        Values(List);
        for I := 1 to List.Count() do begin
            V := Round(List.Get(I), Step);
            if I > 1 then
                Result += '|';
            Result += Format(V, Len, Fmt);
        end;
    end;

    local procedure FieldRow(FieldNo: Integer; Len: Integer; Fmt: Text) Result: Text
    var
        Rec: Record "LT Dec Field Fmt Str Row";
        List: List of [Decimal];
        I: Integer;
    begin
        Values(List);
        for I := 1 to List.Count() do begin
            SetValue(Rec, FieldNo, List.Get(I));
            if I > 1 then
                Result += '|';
            case FieldNo of
                2:
                    Result += Format(Rec.D02, Len, Fmt);
                3:
                    Result += Format(Rec.D25, Len, Fmt);
                4:
                    Result += Format(Rec.D05, Len, Fmt);
                5:
                    Result += Format(Rec.D22, Len, Fmt);
                6:
                    Result += Format(Rec.D00, Len, Fmt);
                7:
                    Result += Format(Rec.AFX, Len, Fmt);
                8:
                    Result += Format(Rec.AF1, Len, Fmt);
                9:
                    Result += Format(Rec.AF2, Len, Fmt);
            end;
        end;
    end;

    local procedure FieldRefRow(FieldNo: Integer; Fmt: Text) Result: Text
    var
        Rec: Record "LT Dec Field Fmt Str Row";
        RecRef: RecordRef;
        FRef: FieldRef;
        List: List of [Decimal];
        I: Integer;
    begin
        Values(List);
        for I := 1 to List.Count() do begin
            SetValue(Rec, FieldNo, List.Get(I));
            RecRef.GetTable(Rec);
            FRef := RecRef.Field(FieldNo);
            if I > 1 then
                Result += '|';
            Result += Format(FRef, 0, Fmt);
        end;
    end;

    local procedure FieldRefValueRow(FieldNo: Integer; Fmt: Text) Result: Text
    var
        Rec: Record "LT Dec Field Fmt Str Row";
        RecRef: RecordRef;
        FRef: FieldRef;
        List: List of [Decimal];
        I: Integer;
    begin
        Values(List);
        for I := 1 to List.Count() do begin
            SetValue(Rec, FieldNo, List.Get(I));
            RecRef.GetTable(Rec);
            FRef := RecRef.Field(FieldNo);
            if I > 1 then
                Result += '|';
            Result += Format(FRef.Value, 0, Fmt);
        end;
    end;

    // The value goes into the field through a FieldRef, as measured.
    local procedure SetValue(var Rec: Record "LT Dec Field Fmt Str Row"; FieldNo: Integer; V: Decimal)
    var
        RecRef: RecordRef;
        FRef: FieldRef;
    begin
        Rec.Init();
        RecRef.GetTable(Rec);
        FRef := RecRef.Field(FieldNo);
        FRef.Value := V;
        RecRef.SetTable(Rec);
    end;
}
