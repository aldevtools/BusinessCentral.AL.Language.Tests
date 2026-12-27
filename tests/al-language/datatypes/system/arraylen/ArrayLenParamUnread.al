// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-arraylen-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 74603 "LT ClT Rec" and enum 74602 "LT ClT Color" (collections/Fixtures.al)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (array parameters of another shape); pull request 10204.
// ArrayLen of an array parameter whose elements are never read, written or compared: the callee only calls ArrayLen(M) and ArrayLen(M, Dimension) and the caller's array was never assigned.
//   Element types: Integer, Text, Decimal, Boolean, Record, Variant, Codeunit, JsonObject, RecordRef, TextBuilder and Enum, in arrays of rank 1 to 4 (declared array[3], array[3, 4], array[2, 3, 4], array[2, 2, 2, 2]) called with the declared shape and with other shapes and counts,
//   for a 'var' parameter and for a by-value parameter. Each observation is ArrayLen(M) / ArrayLen(M, 1) / ... of the callee.
// BC versions: 27, 28, 29

codeunit 99706 "LT Array Len Param Unread"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ArrayLen_Unread_Integer()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of Integer;
        A1_3: array[3] of Integer;
        A1_5: array[5] of Integer;
        A2_4x3: array[4, 3] of Integer;
        A2_3x4: array[3, 4] of Integer;
        A2_2x2: array[2, 2] of Integer;
        A3_4x3x2: array[4, 3, 2] of Integer;
        A3_2x2x2: array[2, 2, 2] of Integer;
        A4_1x2x2x4: array[1, 2, 2, 4] of Integer;
        A4_2x1x2x2: array[2, 1, 2, 2] of Integer;
    begin
        Observer.Observe('1D var caller 2', LenInteger1V(A1_2));
        Observer.Observe('1D value caller 2', LenInteger1B(A1_2));
        Observer.Observe('1D var caller 3', LenInteger1V(A1_3));
        Observer.Observe('1D value caller 3', LenInteger1B(A1_3));
        Observer.Observe('1D var caller 5', LenInteger1V(A1_5));
        Observer.Observe('1D value caller 5', LenInteger1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenInteger2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenInteger2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenInteger2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenInteger2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenInteger2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenInteger2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenInteger3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenInteger3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenInteger3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenInteger3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenInteger4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenInteger4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenInteger4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenInteger4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_Text()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of Text;
        A1_3: array[3] of Text;
        A1_5: array[5] of Text;
        A2_4x3: array[4, 3] of Text;
        A2_3x4: array[3, 4] of Text;
        A2_2x2: array[2, 2] of Text;
        A3_4x3x2: array[4, 3, 2] of Text;
        A3_2x2x2: array[2, 2, 2] of Text;
        A4_1x2x2x4: array[1, 2, 2, 4] of Text;
        A4_2x1x2x2: array[2, 1, 2, 2] of Text;
    begin
        Observer.Observe('1D var caller 2', LenText1V(A1_2));
        Observer.Observe('1D value caller 2', LenText1B(A1_2));
        Observer.Observe('1D var caller 3', LenText1V(A1_3));
        Observer.Observe('1D value caller 3', LenText1B(A1_3));
        Observer.Observe('1D var caller 5', LenText1V(A1_5));
        Observer.Observe('1D value caller 5', LenText1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenText2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenText2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenText2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenText2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenText2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenText2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenText3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenText3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenText3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenText3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenText4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenText4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenText4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenText4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_Decimal()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of Decimal;
        A1_3: array[3] of Decimal;
        A1_5: array[5] of Decimal;
        A2_4x3: array[4, 3] of Decimal;
        A2_3x4: array[3, 4] of Decimal;
        A2_2x2: array[2, 2] of Decimal;
        A3_4x3x2: array[4, 3, 2] of Decimal;
        A3_2x2x2: array[2, 2, 2] of Decimal;
        A4_1x2x2x4: array[1, 2, 2, 4] of Decimal;
        A4_2x1x2x2: array[2, 1, 2, 2] of Decimal;
    begin
        Observer.Observe('1D var caller 2', LenDecimal1V(A1_2));
        Observer.Observe('1D value caller 2', LenDecimal1B(A1_2));
        Observer.Observe('1D var caller 3', LenDecimal1V(A1_3));
        Observer.Observe('1D value caller 3', LenDecimal1B(A1_3));
        Observer.Observe('1D var caller 5', LenDecimal1V(A1_5));
        Observer.Observe('1D value caller 5', LenDecimal1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenDecimal2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenDecimal2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenDecimal2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenDecimal2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenDecimal2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenDecimal2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenDecimal3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenDecimal3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenDecimal3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenDecimal3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenDecimal4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenDecimal4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenDecimal4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenDecimal4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_Boolean()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of Boolean;
        A1_3: array[3] of Boolean;
        A1_5: array[5] of Boolean;
        A2_4x3: array[4, 3] of Boolean;
        A2_3x4: array[3, 4] of Boolean;
        A2_2x2: array[2, 2] of Boolean;
        A3_4x3x2: array[4, 3, 2] of Boolean;
        A3_2x2x2: array[2, 2, 2] of Boolean;
        A4_1x2x2x4: array[1, 2, 2, 4] of Boolean;
        A4_2x1x2x2: array[2, 1, 2, 2] of Boolean;
    begin
        Observer.Observe('1D var caller 2', LenBoolean1V(A1_2));
        Observer.Observe('1D value caller 2', LenBoolean1B(A1_2));
        Observer.Observe('1D var caller 3', LenBoolean1V(A1_3));
        Observer.Observe('1D value caller 3', LenBoolean1B(A1_3));
        Observer.Observe('1D var caller 5', LenBoolean1V(A1_5));
        Observer.Observe('1D value caller 5', LenBoolean1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenBoolean2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenBoolean2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenBoolean2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenBoolean2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenBoolean2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenBoolean2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenBoolean3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenBoolean3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenBoolean3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenBoolean3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenBoolean4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenBoolean4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenBoolean4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenBoolean4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_Record()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of Record "LT ClT Rec";
        A1_3: array[3] of Record "LT ClT Rec";
        A1_5: array[5] of Record "LT ClT Rec";
        A2_4x3: array[4, 3] of Record "LT ClT Rec";
        A2_3x4: array[3, 4] of Record "LT ClT Rec";
        A2_2x2: array[2, 2] of Record "LT ClT Rec";
        A3_4x3x2: array[4, 3, 2] of Record "LT ClT Rec";
        A3_2x2x2: array[2, 2, 2] of Record "LT ClT Rec";
        A4_1x2x2x4: array[1, 2, 2, 4] of Record "LT ClT Rec";
        A4_2x1x2x2: array[2, 1, 2, 2] of Record "LT ClT Rec";
    begin
        Observer.Observe('1D var caller 2', LenRecord1V(A1_2));
        Observer.Observe('1D value caller 2', LenRecord1B(A1_2));
        Observer.Observe('1D var caller 3', LenRecord1V(A1_3));
        Observer.Observe('1D value caller 3', LenRecord1B(A1_3));
        Observer.Observe('1D var caller 5', LenRecord1V(A1_5));
        Observer.Observe('1D value caller 5', LenRecord1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenRecord2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenRecord2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenRecord2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenRecord2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenRecord2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenRecord2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenRecord3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenRecord3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenRecord3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenRecord3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenRecord4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenRecord4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenRecord4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenRecord4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_Variant()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of Variant;
        A1_3: array[3] of Variant;
        A1_5: array[5] of Variant;
        A2_4x3: array[4, 3] of Variant;
        A2_3x4: array[3, 4] of Variant;
        A2_2x2: array[2, 2] of Variant;
        A3_4x3x2: array[4, 3, 2] of Variant;
        A3_2x2x2: array[2, 2, 2] of Variant;
        A4_1x2x2x4: array[1, 2, 2, 4] of Variant;
        A4_2x1x2x2: array[2, 1, 2, 2] of Variant;
    begin
        Observer.Observe('1D var caller 2', LenVariant1V(A1_2));
        Observer.Observe('1D value caller 2', LenVariant1B(A1_2));
        Observer.Observe('1D var caller 3', LenVariant1V(A1_3));
        Observer.Observe('1D value caller 3', LenVariant1B(A1_3));
        Observer.Observe('1D var caller 5', LenVariant1V(A1_5));
        Observer.Observe('1D value caller 5', LenVariant1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenVariant2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenVariant2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenVariant2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenVariant2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenVariant2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenVariant2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenVariant3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenVariant3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenVariant3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenVariant3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenVariant4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenVariant4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenVariant4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenVariant4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of Codeunit "Probe Observer";
        A1_3: array[3] of Codeunit "Probe Observer";
        A1_5: array[5] of Codeunit "Probe Observer";
        A2_4x3: array[4, 3] of Codeunit "Probe Observer";
        A2_3x4: array[3, 4] of Codeunit "Probe Observer";
        A2_2x2: array[2, 2] of Codeunit "Probe Observer";
        A3_4x3x2: array[4, 3, 2] of Codeunit "Probe Observer";
        A3_2x2x2: array[2, 2, 2] of Codeunit "Probe Observer";
        A4_1x2x2x4: array[1, 2, 2, 4] of Codeunit "Probe Observer";
        A4_2x1x2x2: array[2, 1, 2, 2] of Codeunit "Probe Observer";
    begin
        Observer.Observe('1D var caller 2', LenCodeunit1V(A1_2));
        Observer.Observe('1D value caller 2', LenCodeunit1B(A1_2));
        Observer.Observe('1D var caller 3', LenCodeunit1V(A1_3));
        Observer.Observe('1D value caller 3', LenCodeunit1B(A1_3));
        Observer.Observe('1D var caller 5', LenCodeunit1V(A1_5));
        Observer.Observe('1D value caller 5', LenCodeunit1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenCodeunit2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenCodeunit2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenCodeunit2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenCodeunit2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenCodeunit2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenCodeunit2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenCodeunit3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenCodeunit3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenCodeunit3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenCodeunit3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenCodeunit4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenCodeunit4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenCodeunit4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenCodeunit4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_JsonObject()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of JsonObject;
        A1_3: array[3] of JsonObject;
        A1_5: array[5] of JsonObject;
        A2_4x3: array[4, 3] of JsonObject;
        A2_3x4: array[3, 4] of JsonObject;
        A2_2x2: array[2, 2] of JsonObject;
        A3_4x3x2: array[4, 3, 2] of JsonObject;
        A3_2x2x2: array[2, 2, 2] of JsonObject;
        A4_1x2x2x4: array[1, 2, 2, 4] of JsonObject;
        A4_2x1x2x2: array[2, 1, 2, 2] of JsonObject;
    begin
        Observer.Observe('1D var caller 2', LenJsonObject1V(A1_2));
        Observer.Observe('1D value caller 2', LenJsonObject1B(A1_2));
        Observer.Observe('1D var caller 3', LenJsonObject1V(A1_3));
        Observer.Observe('1D value caller 3', LenJsonObject1B(A1_3));
        Observer.Observe('1D var caller 5', LenJsonObject1V(A1_5));
        Observer.Observe('1D value caller 5', LenJsonObject1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenJsonObject2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenJsonObject2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenJsonObject2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenJsonObject2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenJsonObject2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenJsonObject2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenJsonObject3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenJsonObject3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenJsonObject3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenJsonObject3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenJsonObject4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenJsonObject4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenJsonObject4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenJsonObject4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of RecordRef;
        A1_3: array[3] of RecordRef;
        A1_5: array[5] of RecordRef;
        A2_4x3: array[4, 3] of RecordRef;
        A2_3x4: array[3, 4] of RecordRef;
        A2_2x2: array[2, 2] of RecordRef;
        A3_4x3x2: array[4, 3, 2] of RecordRef;
        A3_2x2x2: array[2, 2, 2] of RecordRef;
        A4_1x2x2x4: array[1, 2, 2, 4] of RecordRef;
        A4_2x1x2x2: array[2, 1, 2, 2] of RecordRef;
    begin
        Observer.Observe('1D var caller 2', LenRecordRef1V(A1_2));
        Observer.Observe('1D value caller 2', LenRecordRef1B(A1_2));
        Observer.Observe('1D var caller 3', LenRecordRef1V(A1_3));
        Observer.Observe('1D value caller 3', LenRecordRef1B(A1_3));
        Observer.Observe('1D var caller 5', LenRecordRef1V(A1_5));
        Observer.Observe('1D value caller 5', LenRecordRef1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenRecordRef2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenRecordRef2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenRecordRef2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenRecordRef2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenRecordRef2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenRecordRef2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenRecordRef3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenRecordRef3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenRecordRef3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenRecordRef3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenRecordRef4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenRecordRef4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenRecordRef4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenRecordRef4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_TextBuilder()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of TextBuilder;
        A1_3: array[3] of TextBuilder;
        A1_5: array[5] of TextBuilder;
        A2_4x3: array[4, 3] of TextBuilder;
        A2_3x4: array[3, 4] of TextBuilder;
        A2_2x2: array[2, 2] of TextBuilder;
        A3_4x3x2: array[4, 3, 2] of TextBuilder;
        A3_2x2x2: array[2, 2, 2] of TextBuilder;
        A4_1x2x2x4: array[1, 2, 2, 4] of TextBuilder;
        A4_2x1x2x2: array[2, 1, 2, 2] of TextBuilder;
    begin
        Observer.Observe('1D var caller 2', LenTextBuilder1V(A1_2));
        Observer.Observe('1D value caller 2', LenTextBuilder1B(A1_2));
        Observer.Observe('1D var caller 3', LenTextBuilder1V(A1_3));
        Observer.Observe('1D value caller 3', LenTextBuilder1B(A1_3));
        Observer.Observe('1D var caller 5', LenTextBuilder1V(A1_5));
        Observer.Observe('1D value caller 5', LenTextBuilder1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenTextBuilder2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenTextBuilder2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenTextBuilder2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenTextBuilder2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenTextBuilder2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenTextBuilder2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenTextBuilder3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenTextBuilder3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenTextBuilder3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenTextBuilder3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenTextBuilder4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenTextBuilder4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenTextBuilder4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenTextBuilder4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayLen_Unread_Enum()
    var
        Observer: Codeunit "Probe Observer";
        A1_2: array[2] of Enum "LT ClT Color";
        A1_3: array[3] of Enum "LT ClT Color";
        A1_5: array[5] of Enum "LT ClT Color";
        A2_4x3: array[4, 3] of Enum "LT ClT Color";
        A2_3x4: array[3, 4] of Enum "LT ClT Color";
        A2_2x2: array[2, 2] of Enum "LT ClT Color";
        A3_4x3x2: array[4, 3, 2] of Enum "LT ClT Color";
        A3_2x2x2: array[2, 2, 2] of Enum "LT ClT Color";
        A4_1x2x2x4: array[1, 2, 2, 4] of Enum "LT ClT Color";
        A4_2x1x2x2: array[2, 1, 2, 2] of Enum "LT ClT Color";
    begin
        Observer.Observe('1D var caller 2', LenEnum1V(A1_2));
        Observer.Observe('1D value caller 2', LenEnum1B(A1_2));
        Observer.Observe('1D var caller 3', LenEnum1V(A1_3));
        Observer.Observe('1D value caller 3', LenEnum1B(A1_3));
        Observer.Observe('1D var caller 5', LenEnum1V(A1_5));
        Observer.Observe('1D value caller 5', LenEnum1B(A1_5));
        Observer.Observe('2D var caller 4x3', LenEnum2V(A2_4x3));
        Observer.Observe('2D value caller 4x3', LenEnum2B(A2_4x3));
        Observer.Observe('2D var caller 3x4', LenEnum2V(A2_3x4));
        Observer.Observe('2D value caller 3x4', LenEnum2B(A2_3x4));
        Observer.Observe('2D var caller 2x2', LenEnum2V(A2_2x2));
        Observer.Observe('2D value caller 2x2', LenEnum2B(A2_2x2));
        Observer.Observe('3D var caller 4x3x2', LenEnum3V(A3_4x3x2));
        Observer.Observe('3D value caller 4x3x2', LenEnum3B(A3_4x3x2));
        Observer.Observe('3D var caller 2x2x2', LenEnum3V(A3_2x2x2));
        Observer.Observe('3D value caller 2x2x2', LenEnum3B(A3_2x2x2));
        Observer.Observe('4D var caller 1x2x2x4', LenEnum4V(A4_1x2x2x4));
        Observer.Observe('4D value caller 1x2x2x4', LenEnum4B(A4_1x2x2x4));
        Observer.Observe('4D var caller 2x1x2x2', LenEnum4V(A4_2x1x2x2));
        Observer.Observe('4D value caller 2x1x2x2', LenEnum4B(A4_2x1x2x2));
        Observer.Expect('1D var caller 2', '2/2');
        Observer.Expect('1D value caller 2', '2/2');
        Observer.Expect('1D var caller 3', '3/3');
        Observer.Expect('1D value caller 3', '3/3');
        Observer.Expect('1D var caller 5', '5/5');
        Observer.Expect('1D value caller 5', '5/5');
        Observer.Expect('2D var caller 4x3', '12/4/3');
        Observer.Expect('2D value caller 4x3', '12/4/3');
        Observer.Expect('2D var caller 3x4', '12/3/4');
        Observer.Expect('2D value caller 3x4', '12/3/4');
        Observer.Expect('2D var caller 2x2', '4/2/2');
        Observer.Expect('2D value caller 2x2', '4/2/2');
        Observer.Expect('3D var caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D value caller 4x3x2', '24/4/3/2');
        Observer.Expect('3D var caller 2x2x2', '8/2/2/2');
        Observer.Expect('3D value caller 2x2x2', '8/2/2/2');
        Observer.Expect('4D var caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D value caller 1x2x2x4', '16/1/2/2/4');
        Observer.Expect('4D var caller 2x1x2x2', '8/2/1/2/2');
        Observer.Expect('4D value caller 2x1x2x2', '8/2/1/2/2');
        Observer.Verify();
    end;

    local procedure LenInteger1V(var M: array[3] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenInteger1B(M: array[3] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenInteger2V(var M: array[3, 4] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenInteger2B(M: array[3, 4] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenInteger3V(var M: array[2, 3, 4] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenInteger3B(M: array[2, 3, 4] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenInteger4V(var M: array[2, 2, 2, 2] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenInteger4B(M: array[2, 2, 2, 2] of Integer): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenText1V(var M: array[3] of Text): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenText1B(M: array[3] of Text): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenText2V(var M: array[3, 4] of Text): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenText2B(M: array[3, 4] of Text): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenText3V(var M: array[2, 3, 4] of Text): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenText3B(M: array[2, 3, 4] of Text): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenText4V(var M: array[2, 2, 2, 2] of Text): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenText4B(M: array[2, 2, 2, 2] of Text): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenDecimal1V(var M: array[3] of Decimal): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenDecimal1B(M: array[3] of Decimal): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenDecimal2V(var M: array[3, 4] of Decimal): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenDecimal2B(M: array[3, 4] of Decimal): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenDecimal3V(var M: array[2, 3, 4] of Decimal): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenDecimal3B(M: array[2, 3, 4] of Decimal): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenDecimal4V(var M: array[2, 2, 2, 2] of Decimal): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenDecimal4B(M: array[2, 2, 2, 2] of Decimal): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenBoolean1V(var M: array[3] of Boolean): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenBoolean1B(M: array[3] of Boolean): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenBoolean2V(var M: array[3, 4] of Boolean): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenBoolean2B(M: array[3, 4] of Boolean): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenBoolean3V(var M: array[2, 3, 4] of Boolean): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenBoolean3B(M: array[2, 3, 4] of Boolean): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenBoolean4V(var M: array[2, 2, 2, 2] of Boolean): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenBoolean4B(M: array[2, 2, 2, 2] of Boolean): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenRecord1V(var M: array[3] of Record "LT ClT Rec"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenRecord1B(M: array[3] of Record "LT ClT Rec"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenRecord2V(var M: array[3, 4] of Record "LT ClT Rec"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenRecord2B(M: array[3, 4] of Record "LT ClT Rec"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenRecord3V(var M: array[2, 3, 4] of Record "LT ClT Rec"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenRecord3B(M: array[2, 3, 4] of Record "LT ClT Rec"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenRecord4V(var M: array[2, 2, 2, 2] of Record "LT ClT Rec"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenRecord4B(M: array[2, 2, 2, 2] of Record "LT ClT Rec"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenVariant1V(var M: array[3] of Variant): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenVariant1B(M: array[3] of Variant): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenVariant2V(var M: array[3, 4] of Variant): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenVariant2B(M: array[3, 4] of Variant): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenVariant3V(var M: array[2, 3, 4] of Variant): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenVariant3B(M: array[2, 3, 4] of Variant): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenVariant4V(var M: array[2, 2, 2, 2] of Variant): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenVariant4B(M: array[2, 2, 2, 2] of Variant): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenCodeunit1V(var M: array[3] of Codeunit "Probe Observer"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenCodeunit1B(M: array[3] of Codeunit "Probe Observer"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenCodeunit2V(var M: array[3, 4] of Codeunit "Probe Observer"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenCodeunit2B(M: array[3, 4] of Codeunit "Probe Observer"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenCodeunit3V(var M: array[2, 3, 4] of Codeunit "Probe Observer"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenCodeunit3B(M: array[2, 3, 4] of Codeunit "Probe Observer"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenCodeunit4V(var M: array[2, 2, 2, 2] of Codeunit "Probe Observer"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenCodeunit4B(M: array[2, 2, 2, 2] of Codeunit "Probe Observer"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenJsonObject1V(var M: array[3] of JsonObject): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenJsonObject1B(M: array[3] of JsonObject): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenJsonObject2V(var M: array[3, 4] of JsonObject): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenJsonObject2B(M: array[3, 4] of JsonObject): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenJsonObject3V(var M: array[2, 3, 4] of JsonObject): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenJsonObject3B(M: array[2, 3, 4] of JsonObject): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenJsonObject4V(var M: array[2, 2, 2, 2] of JsonObject): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenJsonObject4B(M: array[2, 2, 2, 2] of JsonObject): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenRecordRef1V(var M: array[3] of RecordRef): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenRecordRef1B(M: array[3] of RecordRef): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenRecordRef2V(var M: array[3, 4] of RecordRef): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenRecordRef2B(M: array[3, 4] of RecordRef): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenRecordRef3V(var M: array[2, 3, 4] of RecordRef): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenRecordRef3B(M: array[2, 3, 4] of RecordRef): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenRecordRef4V(var M: array[2, 2, 2, 2] of RecordRef): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenRecordRef4B(M: array[2, 2, 2, 2] of RecordRef): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenTextBuilder1V(var M: array[3] of TextBuilder): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenTextBuilder1B(M: array[3] of TextBuilder): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenTextBuilder2V(var M: array[3, 4] of TextBuilder): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenTextBuilder2B(M: array[3, 4] of TextBuilder): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenTextBuilder3V(var M: array[2, 3, 4] of TextBuilder): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenTextBuilder3B(M: array[2, 3, 4] of TextBuilder): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenTextBuilder4V(var M: array[2, 2, 2, 2] of TextBuilder): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenTextBuilder4B(M: array[2, 2, 2, 2] of TextBuilder): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenEnum1V(var M: array[3] of Enum "LT ClT Color"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenEnum1B(M: array[3] of Enum "LT ClT Color"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)));
    end;

    local procedure LenEnum2V(var M: array[3, 4] of Enum "LT ClT Color"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenEnum2B(M: array[3, 4] of Enum "LT ClT Color"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)));
    end;

    local procedure LenEnum3V(var M: array[2, 3, 4] of Enum "LT ClT Color"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenEnum3B(M: array[2, 3, 4] of Enum "LT ClT Color"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)));
    end;

    local procedure LenEnum4V(var M: array[2, 2, 2, 2] of Enum "LT ClT Color"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

    local procedure LenEnum4B(M: array[2, 2, 2, 2] of Enum "LT ClT Color"): Text
    begin
        exit(Format(ArrayLen(M)) + '/' + Format(ArrayLen(M, 1)) + '/' + Format(ArrayLen(M, 2)) + '/' + Format(ArrayLen(M, 3)) + '/' + Format(ArrayLen(M, 4)));
    end;

}
