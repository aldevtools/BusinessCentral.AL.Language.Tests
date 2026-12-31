// CLAIM: a text export writes the measured values and separators for every MaxOccurs and MinOccurs of one table element, a sibling pair and a nested pair.
// Each cell is "<port mode>.<data>=<exported text>~...": the helper "XTSO State" builds it.
codeunit 61917 "LT XTS Occurs Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OneTable_VariableText_Fields_HeadOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61500, 'N', '-') + Cell(61500, 'N', '0') + Cell(61500, 'N', '00') + Cell(61500, 'N', '000') + Cell(61500, 'HS1', '0') + Cell(61500, 'HS1', '000') + Cell(61500, 'HSA', '0') + Cell(61500, 'HSA', '000') + Cell(61500, 'HB1', '0') + Cell(61500, 'HB1', '000'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.0=10,A~ph10/0 P10A/0;;N.00=10,A~ph10/0 P20B/0;;N.000=10,A~ph10/0 P20B/0;;HS1.0=~ph10/0 P10A/0;;HS1.000=~ph10/0 P20B/0;;HSA.0=~ph10/0 P10A/0;;HSA.000=~ph10/0 P20B/0;;HB1.0=~ph10/0 P10A/0;;HB1.000=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61500, 'HB2', '00') + Cell(61500, 'HB2', '000') + Cell(61500, 'HQ1', '00') + Cell(61500, 'HQ1', '000') + Cell(61500, 'HQ2', '00') + Cell(61500, 'HQ2', '000') + Cell(61500, 'HP', '00') + Cell(61500, 'HP', '000') + Cell(61500, 'HD2', '00') + Cell(61500, 'HD2', '000'));
        Observer.Expect('cells', 'HB2.00=10,A~ph10/0 P20B/0;;HB2.000=10,A~ph10/0 P20B/0;;HQ1.00=~ph10/0 ;;HQ1.000=~ph10/0 ;;HQ2.00=10,A~ph10/0 P20B/0;;HQ2.000=10,A~ph10/0 P20B/0;;HP.00=~pP0/0;;HP.000=~pP0/0;;HD2.00=10,A~ph10/0 P10A/0;;HD2.000=10,A~ph10/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadOnceMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61500, 'HM2', '00') + Cell(61500, 'HM2', '000') + Cell(61500, 'HI', '00') + Cell(61500, 'HI', '000') + Cell(61500, 'HDC', '00') + Cell(61500, 'HDC', '000') + Cell(61500, 'HNX', '00') + Cell(61500, 'HNX', '000') + Cell(61500, 'HFL', '00') + Cell(61500, 'HFL', '000'));
        Observer.Expect('cells', 'HM2.00=10,A~ph10/0 P20M/0;;HM2.000=10,A~ph10/0 P20M/0;;HI.00=10,A~ph10/0 P15I/0;;HI.000=10,A~ph10/0 P15I/0;;HDC.00=10,A~ph10/0 P20B/0;;HDC.000=10,A~ph10/0 P20B/0;;HNX.00=20,B~ph10/0 P20B/0;;HNX.000=20,B~ph10/0 P30C/0;;HFL.00=10,A~ph10/0 P10A/0;;HFL.000=10,A~ph10/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61501, 'N', '-') + Cell(61501, 'N', '0') + Cell(61501, 'N', '00') + Cell(61501, 'N', '000') + Cell(61501, 'HS1', '0') + Cell(61501, 'HS1', '000') + Cell(61501, 'HSA', '0') + Cell(61501, 'HSA', '000') + Cell(61501, 'HB1', '0') + Cell(61501, 'HB1', '000'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.0=10,A~ph10/0 P10A/0;;N.00=10,A~ph10/0 P20B/0;;N.000=10,A~ph10/0 P20B/0;;HS1.0=~ph10/0 P10A/0;;HS1.000=~ph10/0 P20B/0;;HSA.0=~ph10/0 P10A/0;;HSA.000=~ph10/0 P20B/0;;HB1.0=~ph10/0 P10A/0;;HB1.000=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61501, 'HB2', '00') + Cell(61501, 'HB2', '000') + Cell(61501, 'HQ1', '00') + Cell(61501, 'HQ1', '000') + Cell(61501, 'HQ2', '00') + Cell(61501, 'HQ2', '000') + Cell(61501, 'HP', '00') + Cell(61501, 'HP', '000') + Cell(61501, 'HD2', '00') + Cell(61501, 'HD2', '000'));
        Observer.Expect('cells', 'HB2.00=10,A~ph10/0 P20B/0;;HB2.000=10,A~ph10/0 P20B/0;;HQ1.00=~ph10/0 ;;HQ1.000=~ph10/0 ;;HQ2.00=10,A~ph10/0 P20B/0;;HQ2.000=10,A~ph10/0 P20B/0;;HP.00=~pP0/0;;HP.000=~pP0/0;;HD2.00=10,A~ph10/0 P10A/0;;HD2.000=10,A~ph10/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadOnceMinOnce_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61501, 'HM2', '00') + Cell(61501, 'HM2', '000') + Cell(61501, 'HI', '00') + Cell(61501, 'HI', '000') + Cell(61501, 'HDC', '00') + Cell(61501, 'HDC', '000') + Cell(61501, 'HNX', '00') + Cell(61501, 'HNX', '000') + Cell(61501, 'HFL', '00') + Cell(61501, 'HFL', '000'));
        Observer.Expect('cells', 'HM2.00=10,A~ph10/0 P20M/0;;HM2.000=10,A~ph10/0 P20M/0;;HI.00=10,A~ph10/0 P15I/0;;HI.000=10,A~ph10/0 P15I/0;;HDC.00=10,A~ph10/0 P20B/0;;HDC.000=10,A~ph10/0 P20B/0;;HNX.00=20,B~ph10/0 P20B/0;;HNX.000=20,B~ph10/0 P30C/0;;HFL.00=10,A~ph10/0 P10A/0;;HFL.000=10,A~ph10/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61502, 'N', '-') + Cell(61502, 'N', '0') + Cell(61502, 'N', '00') + Cell(61502, 'N', '000') + Cell(61502, 'HS1', '0') + Cell(61502, 'HS1', '000') + Cell(61502, 'HSA', '0') + Cell(61502, 'HSA', '000') + Cell(61502, 'HB1', '0') + Cell(61502, 'HB1', '000'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.0=10,A~ph10/0 P10A/0;;N.00=10,A|20,B~ph10/0 h20/0 P20B/0;;N.000=10,A|20,B|30,C~ph10/0 h20/0 h30/0 P30C/0;;HS1.0=~ph10/0 P10A/0;;HS1.000=20,B|30,C~ph10/0 h20/0 h30/0 P30C/0;;HSA.0=~ph10/0 P10A/0;;HSA.000=~ph10/0 h20/0 h30/0 P30C/0;;HB1.0=~ph10/0 P10A/0;;HB1.000=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61502, 'HB2', '00') + Cell(61502, 'HB2', '000') + Cell(61502, 'HQ1', '00') + Cell(61502, 'HQ1', '000') + Cell(61502, 'HQ2', '00') + Cell(61502, 'HQ2', '000') + Cell(61502, 'HP', '00') + Cell(61502, 'HP', '000') + Cell(61502, 'HD2', '00') + Cell(61502, 'HD2', '000'));
        Observer.Expect('cells', 'HB2.00=10,A~ph10/0 h20/0 P20B/0;;HB2.000=10,A~ph10/0 h20/0 P20B/0;;HQ1.00=~ph10/0 ;;HQ1.000=~ph10/0 ;;HQ2.00=10,A~ph10/0 h20/0 ;;HQ2.000=10,A~ph10/0 h20/0 ;;HP.00=~pP0/0;;HP.000=~pP0/0;;HD2.00=10,A~ph10/0 P10A/0;;HD2.000=10,A|30,C~ph10/0 h30/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61502, 'HM2', '00') + Cell(61502, 'HM2', '000') + Cell(61502, 'HI', '00') + Cell(61502, 'HI', '000') + Cell(61502, 'HDC', '00') + Cell(61502, 'HDC', '000') + Cell(61502, 'HNX', '00') + Cell(61502, 'HNX', '000') + Cell(61502, 'HFL', '00') + Cell(61502, 'HFL', '000'));
        Observer.Expect('cells', 'HM2.00=10,A|20,M~ph10/0 h20/0 P20M/0;;HM2.000=10,A|20,M|30,C~ph10/0 h20/0 h30/0 P30C/0;;HI.00=10,A|15,I|20,B~ph10/0 h15/0 h20/0 P20B/0;;HI.000=10,A|15,I|20,B|30,C~ph10/0 h15/0 h20/0 h30/0 P30C/0;;HDC.00=10,A|20,B~ph10/0 h20/0 P20B/0;;HDC.000=10,A|20,B|30,C~ph10/0 h20/0 h30/0 P30C/0;;HNX.00=20,B~ph10/0 P20B/0;;HNX.000=20,B|30,C~ph10/0 h30/0 P30C/0;;HFL.00=10,A~ph10/0 P10A/0;;HFL.000=10,A|30,C~ph10/0 h30/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61503, 'N', '-') + Cell(61503, 'N', '0') + Cell(61503, 'N', '00') + Cell(61503, 'N', '000') + Cell(61503, 'HS1', '0') + Cell(61503, 'HS1', '000') + Cell(61503, 'HSA', '0') + Cell(61503, 'HSA', '000') + Cell(61503, 'HB1', '0') + Cell(61503, 'HB1', '000'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.0=10,A~ph10/0 P10A/0;;N.00=10,A|20,B~ph10/0 h20/0 P20B/0;;N.000=10,A|20,B|30,C~ph10/0 h20/0 h30/0 P30C/0;;HS1.0=~ph10/0 P10A/0;;HS1.000=20,B|30,C~ph10/0 h20/0 h30/0 P30C/0;;HSA.0=~ph10/0 P10A/0;;HSA.000=~ph10/0 h20/0 h30/0 P30C/0;;HB1.0=~ph10/0 P10A/0;;HB1.000=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61503, 'HB2', '00') + Cell(61503, 'HB2', '000') + Cell(61503, 'HQ1', '00') + Cell(61503, 'HQ1', '000') + Cell(61503, 'HQ2', '00') + Cell(61503, 'HQ2', '000') + Cell(61503, 'HP', '00') + Cell(61503, 'HP', '000') + Cell(61503, 'HD2', '00') + Cell(61503, 'HD2', '000'));
        Observer.Expect('cells', 'HB2.00=10,A~ph10/0 h20/0 P20B/0;;HB2.000=10,A~ph10/0 h20/0 P20B/0;;HQ1.00=~ph10/0 ;;HQ1.000=~ph10/0 ;;HQ2.00=10,A~ph10/0 h20/0 ;;HQ2.000=10,A~ph10/0 h20/0 ;;HP.00=~pP0/0;;HP.000=~pP0/0;;HD2.00=10,A~ph10/0 P10A/0;;HD2.000=10,A|30,C~ph10/0 h30/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Fields_HeadUnboundedMinOnce_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61503, 'HM2', '00') + Cell(61503, 'HM2', '000') + Cell(61503, 'HI', '00') + Cell(61503, 'HI', '000') + Cell(61503, 'HDC', '00') + Cell(61503, 'HDC', '000') + Cell(61503, 'HNX', '00') + Cell(61503, 'HNX', '000') + Cell(61503, 'HFL', '00') + Cell(61503, 'HFL', '000'));
        Observer.Expect('cells', 'HM2.00=10,A|20,M~ph10/0 h20/0 P20M/0;;HM2.000=10,A|20,M|30,C~ph10/0 h20/0 h30/0 P30C/0;;HI.00=10,A|15,I|20,B~ph10/0 h15/0 h20/0 P20B/0;;HI.000=10,A|15,I|20,B|30,C~ph10/0 h15/0 h20/0 h30/0 P30C/0;;HDC.00=10,A|20,B~ph10/0 h20/0 P20B/0;;HDC.000=10,A|20,B|30,C~ph10/0 h20/0 h30/0 P30C/0;;HNX.00=20,B~ph10/0 P20B/0;;HNX.000=20,B|30,C~ph10/0 h30/0 P30C/0;;HFL.00=10,A~ph10/0 P10A/0;;HFL.000=10,A|30,C~ph10/0 h30/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Texts_HeadOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61504, 'N', '-') + Cell(61504, 'N', '0') + Cell(61504, 'N', '00') + Cell(61504, 'N', '000') + Cell(61504, 'HS1', '0') + Cell(61504, 'HS1', '000') + Cell(61504, 'HSA', '0') + Cell(61504, 'HSA', '000') + Cell(61504, 'HB1', '0') + Cell(61504, 'HB1', '000'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.0=10,A~ph10/0 P10A/0;;N.00=10,A~ph10/0 P20B/0;;N.000=10,A~ph10/0 P20B/0;;HS1.0=~ph10/0 P10A/0;;HS1.000=~ph10/0 P20B/0;;HSA.0=~ph10/0 P10A/0;;HSA.000=~ph10/0 P20B/0;;HB1.0=~ph10/0 P10A/0;;HB1.000=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Texts_HeadOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61504, 'HB2', '00') + Cell(61504, 'HB2', '000') + Cell(61504, 'HQ1', '00') + Cell(61504, 'HQ1', '000') + Cell(61504, 'HQ2', '00') + Cell(61504, 'HQ2', '000') + Cell(61504, 'HP', '00') + Cell(61504, 'HP', '000') + Cell(61504, 'HD2', '00') + Cell(61504, 'HD2', '000'));
        Observer.Expect('cells', 'HB2.00=10,A~ph10/0 P20B/0;;HB2.000=10,A~ph10/0 P20B/0;;HQ1.00=~ph10/0 ;;HQ1.000=~ph10/0 ;;HQ2.00=10,A~ph10/0 P20B/0;;HQ2.000=10,A~ph10/0 P20B/0;;HP.00=~pP0/0;;HP.000=~pP0/0;;HD2.00=10,A~ph10/0 P10A/0;;HD2.000=10,A~ph10/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_VariableText_Texts_HeadOnceMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61504, 'HM2', '00') + Cell(61504, 'HM2', '000') + Cell(61504, 'HI', '00') + Cell(61504, 'HI', '000') + Cell(61504, 'HDC', '00') + Cell(61504, 'HDC', '000') + Cell(61504, 'HNX', '00') + Cell(61504, 'HNX', '000') + Cell(61504, 'HFL', '00') + Cell(61504, 'HFL', '000'));
        Observer.Expect('cells', 'HM2.00=10,A~ph10/0 P20M/0;;HM2.000=10,A~ph10/0 P20M/0;;HI.00=10,A~ph10/0 P15I/0;;HI.000=10,A~ph10/0 P15I/0;;HDC.00=10,A~ph10/0 P20B/0;;HDC.000=10,A~ph10/0 P20B/0;;HNX.00=20,B~ph10/0 P20B/0;;HNX.000=20,B~ph10/0 P30C/0;;HFL.00=10,A~ph10/0 P10A/0;;HFL.000=10,A~ph10/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_FixedText_Fields_HeadOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61505, 'N', '-') + Cell(61505, 'N', '0') + Cell(61505, 'N', '00') + Cell(61505, 'N', '000') + Cell(61505, 'HS1', '0') + Cell(61505, 'HS1', '000') + Cell(61505, 'HSA', '0') + Cell(61505, 'HSA', '000') + Cell(61505, 'HB1', '0') + Cell(61505, 'HB1', '000'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.0=10   A   ~ph10/0 P10A/0;;N.00=10   A   ~ph10/0 P20B/0;;N.000=10   A   ~ph10/0 P20B/0;;HS1.0=~ph10/0 P10A/0;;HS1.000=~ph10/0 P20B/0;;HSA.0=~ph10/0 P10A/0;;HSA.000=~ph10/0 P20B/0;;HB1.0=~ph10/0 P10A/0;;HB1.000=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_FixedText_Fields_HeadOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61505, 'HB2', '00') + Cell(61505, 'HB2', '000') + Cell(61505, 'HQ1', '00') + Cell(61505, 'HQ1', '000') + Cell(61505, 'HQ2', '00') + Cell(61505, 'HQ2', '000') + Cell(61505, 'HP', '00') + Cell(61505, 'HP', '000') + Cell(61505, 'HD2', '00') + Cell(61505, 'HD2', '000'));
        Observer.Expect('cells', 'HB2.00=10   A   ~ph10/0 P20B/0;;HB2.000=10   A   ~ph10/0 P20B/0;;HQ1.00=~ph10/0 ;;HQ1.000=~ph10/0 ;;HQ2.00=10   A   ~ph10/0 P20B/0;;HQ2.000=10   A   ~ph10/0 P20B/0;;HP.00=~pP0/0;;HP.000=~pP0/0;;HD2.00=10   A   ~ph10/0 P10A/0;;HD2.000=10   A   ~ph10/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_FixedText_Fields_HeadOnceMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61505, 'HM2', '00') + Cell(61505, 'HM2', '000') + Cell(61505, 'HI', '00') + Cell(61505, 'HI', '000') + Cell(61505, 'HDC', '00') + Cell(61505, 'HDC', '000') + Cell(61505, 'HNX', '00') + Cell(61505, 'HNX', '000') + Cell(61505, 'HFL', '00') + Cell(61505, 'HFL', '000'));
        Observer.Expect('cells', 'HM2.00=10   A   ~ph10/0 P20M/0;;HM2.000=10   A   ~ph10/0 P20M/0;;HI.00=10   A   ~ph10/0 P15I/0;;HI.000=10   A   ~ph10/0 P15I/0;;HDC.00=10   A   ~ph10/0 P20B/0;;HDC.000=10   A   ~ph10/0 P20B/0;;HNX.00=20   B   ~ph10/0 P20B/0;;HNX.000=20   B   ~ph10/0 P30C/0;;HFL.00=10   A   ~ph10/0 P10A/0;;HFL.000=10   A   ~ph10/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_FixedText_Fields_HeadUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61506, 'N', '-') + Cell(61506, 'N', '0') + Cell(61506, 'N', '00') + Cell(61506, 'N', '000') + Cell(61506, 'HS1', '0') + Cell(61506, 'HS1', '000') + Cell(61506, 'HSA', '0') + Cell(61506, 'HSA', '000') + Cell(61506, 'HB1', '0') + Cell(61506, 'HB1', '000'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.0=10   A   ~ph10/0 P10A/0;;N.00=10   A   |20   B   ~ph10/0 h20/0 P20B/0;;N.000=10   A   |20   B   |30   C   ~ph10/0 h20/0 h30/0 P30C/0;;HS1.0=~ph10/0 P10A/0;;HS1.000=20   B   |30   C   ~ph10/0 h20/0 h30/0 P30C/0;;HSA.0=~ph10/0 P10A/0;;HSA.000=~ph10/0 h20/0 h30/0 P30C/0;;HB1.0=~ph10/0 P10A/0;;HB1.000=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_FixedText_Fields_HeadUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61506, 'HB2', '00') + Cell(61506, 'HB2', '000') + Cell(61506, 'HQ1', '00') + Cell(61506, 'HQ1', '000') + Cell(61506, 'HQ2', '00') + Cell(61506, 'HQ2', '000') + Cell(61506, 'HP', '00') + Cell(61506, 'HP', '000') + Cell(61506, 'HD2', '00') + Cell(61506, 'HD2', '000'));
        Observer.Expect('cells', 'HB2.00=10   A   ~ph10/0 h20/0 P20B/0;;HB2.000=10   A   ~ph10/0 h20/0 P20B/0;;HQ1.00=~ph10/0 ;;HQ1.000=~ph10/0 ;;HQ2.00=10   A   ~ph10/0 h20/0 ;;HQ2.000=10   A   ~ph10/0 h20/0 ;;HP.00=~pP0/0;;HP.000=~pP0/0;;HD2.00=10   A   ~ph10/0 P10A/0;;HD2.000=10   A   |30   C   ~ph10/0 h30/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure OneTable_FixedText_Fields_HeadUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61506, 'HM2', '00') + Cell(61506, 'HM2', '000') + Cell(61506, 'HI', '00') + Cell(61506, 'HI', '000') + Cell(61506, 'HDC', '00') + Cell(61506, 'HDC', '000') + Cell(61506, 'HNX', '00') + Cell(61506, 'HNX', '000') + Cell(61506, 'HFL', '00') + Cell(61506, 'HFL', '000'));
        Observer.Expect('cells', 'HM2.00=10   A   |20   M   ~ph10/0 h20/0 P20M/0;;HM2.000=10   A   |20   M   |30   C   ~ph10/0 h20/0 h30/0 P30C/0;;HI.00=10   A   |15   I   |20   B   ~ph10/0 h15/0 h20/0 P20B/0;;HI.000=10   A   |15   I   |20   B   |30   C   ~ph10/0 h15/0 h20/0 h30/0 P30C/0;;HDC.00=10   A   |20   B   ~ph10/0 h20/0 P20B/0;;HDC.000=10   A   |20   B   |30   C   ~ph10/0 h20/0 h30/0 P30C/0;;HNX.00=20   B   ~ph10/0 P20B/0;;HNX.000=20   B   |30   C   ~ph10/0 h30/0 P30C/0;;HFL.00=10   A   ~ph10/0 P10A/0;;HFL.000=10   A   |30   C   ~ph10/0 h30/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61507, 'N', '-') + Cell(61507, 'N', '-o') + Cell(61507, 'N', '-z') + Cell(61507, 'N', '0') + Cell(61507, 'N', '2') + Cell(61507, 'N', '00') + Cell(61507, 'N', '02') + Cell(61507, 'N', '20') + Cell(61507, 'N', '100') + Cell(61507, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1~ph10/0 qc210/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61507, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61508, 'N', '-') + Cell(61508, 'N', '-o') + Cell(61508, 'N', '-z') + Cell(61508, 'N', '0') + Cell(61508, 'N', '2') + Cell(61508, 'N', '00') + Cell(61508, 'N', '02') + Cell(61508, 'N', '20') + Cell(61508, 'N', '100') + Cell(61508, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1~ph10/0 qc210/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61508, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61509, 'N', '-') + Cell(61509, 'N', '-o') + Cell(61509, 'N', '-z') + Cell(61509, 'N', '0') + Cell(61509, 'N', '2') + Cell(61509, 'N', '00') + Cell(61509, 'N', '02') + Cell(61509, 'N', '20') + Cell(61509, 'N', '100') + Cell(61509, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61509, 'N', '212') + Cell(61509, 'HS1', '0') + Cell(61509, 'HS1', '1') + Cell(61509, 'HS1', '22') + Cell(61509, 'HS1', '302') + Cell(61509, 'HSA', '0') + Cell(61509, 'HSA', '1') + Cell(61509, 'HSA', '22') + Cell(61509, 'HSA', '302') + Cell(61509, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HS1.22=@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HS1.302=@~ph10/0 qP20B/0;;HSA.0=@~ph10/0 qP10A/0;;HSA.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HSA.302=@~ph10/0 qP20B/0;;HB1.0=~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61509, 'HB1', '1') + Cell(61509, 'HB1', '22') + Cell(61509, 'HB1', '302') + Cell(61509, 'CS1', '0') + Cell(61509, 'CS1', '1') + Cell(61509, 'CS1', '22') + Cell(61509, 'CS1', '302') + Cell(61509, 'CSA', '0') + Cell(61509, 'CSA', '1') + Cell(61509, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=110,n1~ph10/0 qc110/10 P10A/110n1;;HB1.22=110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HB1.302=110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CS1.0=10,A@~ph10/0 qP10A/0;;CS1.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A@220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;CS1.302=10,A@~ph10/0 qP20B/0;;CSA.0=10,A@~ph10/0 qP10A/0;;CSA.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A@~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61509, 'CSA', '302') + Cell(61509, 'CB1', '0') + Cell(61509, 'CB1', '1') + Cell(61509, 'CB1', '22') + Cell(61509, 'CB1', '302') + Cell(61509, 'HB2', '22') + Cell(61509, 'HB2', '33') + Cell(61509, 'HQ1', '22') + Cell(61509, 'HQ1', '33') + Cell(61509, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A@~ph10/0 qP20B/0;;CB1.0=10,A@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A~ph10/0 qc210/20 P20B/210n1;;CB1.302=10,A@~ph10/0 qP20B/0;;HB2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HB2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61509, 'HQ2', '33') + Cell(61509, 'HP', '22') + Cell(61509, 'HP', '33') + Cell(61509, 'HD2', '22') + Cell(61509, 'HD2', '33') + Cell(61509, 'HM2', '22') + Cell(61509, 'HM2', '33') + Cell(61509, 'HI', '22') + Cell(61509, 'HI', '33') + Cell(61509, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20M/220n2;;HM2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10,A@~ph10/0 qP15I/0;;HI.33=10,A@~ph10/0 qP15I/0;;HDC.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61509, 'HDC', '33') + Cell(61509, 'HNX', '22') + Cell(61509, 'HNX', '33') + Cell(61509, 'HFL', '22') + Cell(61509, 'HFL', '33') + Cell(61509, 'CB2', '22') + Cell(61509, 'CB2', '33') + Cell(61509, 'CQ1', '22') + Cell(61509, 'CQ1', '33') + Cell(61509, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20,B@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A@210,n1~ph10/0 qc210/20 c220/20 P20B/220n2;;CB2.33=10,A@210,n1~ph10/0 qc210/20 c220/20 P20B/220n2;;CQ1.22=10,A~ph10/0 qc210/20 ;;CQ1.33=10,A~ph10/0 qc210/20 ;;CQ2.22=10,A@210,n1~ph10/0 qc210/20 c220/20 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61509, 'CQ2', '33') + Cell(61509, 'CP', '22') + Cell(61509, 'CP', '33') + Cell(61509, 'CD2', '22') + Cell(61509, 'CD2', '33') + Cell(61509, 'CM2', '22') + Cell(61509, 'CM2', '33') + Cell(61509, 'CI', '22') + Cell(61509, 'CI', '33') + Cell(61509, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A@210,n1~ph10/0 qc210/20 c220/20 ;;CP.22=10,A~ph10/0 qP20B/0;;CP.33=10,A~ph10/0 qP20B/0;;CD2.22=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;CD2.33=10,A@210,n1|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CM2.22=10,A@210,n1|220,M~ph10/0 qc210/20 c220/20 P20B/220M;;CM2.33=10,A@210,n1|220,M|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10,A@210,n1|215,I|220,n2~ph10/0 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10,A@210,n1|215,I|220,n2|230,n3~ph10/0 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61509, 'CDC', '33') + Cell(61509, 'CNX', '22') + Cell(61509, 'CNX', '33') + Cell(61509, 'CFL', '22') + Cell(61509, 'CFL', '33') + Cell(61509, 'CH2', '22') + Cell(61509, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10,A@220,n2~ph10/0 qc210/20 P20B/220n2;;CNX.33=10,A@220,n2|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CFL.22=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;CFL.33=10,A@210,n1|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CH2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;CH2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61510, 'N', '-') + Cell(61510, 'N', '-o') + Cell(61510, 'N', '-z') + Cell(61510, 'N', '0') + Cell(61510, 'N', '2') + Cell(61510, 'N', '00') + Cell(61510, 'N', '02') + Cell(61510, 'N', '20') + Cell(61510, 'N', '100') + Cell(61510, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61510, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61511, 'N', '-') + Cell(61511, 'N', '-o') + Cell(61511, 'N', '-z') + Cell(61511, 'N', '0') + Cell(61511, 'N', '2') + Cell(61511, 'N', '00') + Cell(61511, 'N', '02') + Cell(61511, 'N', '20') + Cell(61511, 'N', '100') + Cell(61511, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1~ph10/0 qc210/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61511, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61512, 'N', '-') + Cell(61512, 'N', '-o') + Cell(61512, 'N', '-z') + Cell(61512, 'N', '0') + Cell(61512, 'N', '2') + Cell(61512, 'N', '00') + Cell(61512, 'N', '02') + Cell(61512, 'N', '20') + Cell(61512, 'N', '100') + Cell(61512, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1~ph10/0 qc210/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61512, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61513, 'N', '-') + Cell(61513, 'N', '-o') + Cell(61513, 'N', '-z') + Cell(61513, 'N', '0') + Cell(61513, 'N', '2') + Cell(61513, 'N', '00') + Cell(61513, 'N', '02') + Cell(61513, 'N', '20') + Cell(61513, 'N', '100') + Cell(61513, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61513, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61514, 'N', '-') + Cell(61514, 'N', '-o') + Cell(61514, 'N', '-z') + Cell(61514, 'N', '0') + Cell(61514, 'N', '2') + Cell(61514, 'N', '00') + Cell(61514, 'N', '02') + Cell(61514, 'N', '20') + Cell(61514, 'N', '100') + Cell(61514, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61514, 'N', '212') + Cell(61514, 'HS1', '0') + Cell(61514, 'HS1', '1') + Cell(61514, 'HS1', '22') + Cell(61514, 'HS1', '302') + Cell(61514, 'HSA', '0') + Cell(61514, 'HSA', '1') + Cell(61514, 'HSA', '22') + Cell(61514, 'HSA', '302') + Cell(61514, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HS1.22=@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HS1.302=@~ph10/0 qP20B/0;;HSA.0=@~ph10/0 qP10A/0;;HSA.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HSA.302=@~ph10/0 qP20B/0;;HB1.0=~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61514, 'HB1', '1') + Cell(61514, 'HB1', '22') + Cell(61514, 'HB1', '302') + Cell(61514, 'CS1', '0') + Cell(61514, 'CS1', '1') + Cell(61514, 'CS1', '22') + Cell(61514, 'CS1', '302') + Cell(61514, 'CSA', '0') + Cell(61514, 'CSA', '1') + Cell(61514, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=110,n1~ph10/0 qc110/10 P10A/110n1;;HB1.22=110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HB1.302=110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CS1.0=10,A@~ph10/0 qP10A/0;;CS1.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A@220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;CS1.302=10,A@~ph10/0 qP20B/0;;CSA.0=10,A@~ph10/0 qP10A/0;;CSA.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A@~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61514, 'CSA', '302') + Cell(61514, 'CB1', '0') + Cell(61514, 'CB1', '1') + Cell(61514, 'CB1', '22') + Cell(61514, 'CB1', '302') + Cell(61514, 'HB2', '22') + Cell(61514, 'HB2', '33') + Cell(61514, 'HQ1', '22') + Cell(61514, 'HQ1', '33') + Cell(61514, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A@~ph10/0 qP20B/0;;CB1.0=10,A@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A~ph10/0 qc210/20 P20B/210n1;;CB1.302=10,A@~ph10/0 qP20B/0;;HB2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HB2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61514, 'HQ2', '33') + Cell(61514, 'HP', '22') + Cell(61514, 'HP', '33') + Cell(61514, 'HD2', '22') + Cell(61514, 'HD2', '33') + Cell(61514, 'HM2', '22') + Cell(61514, 'HM2', '33') + Cell(61514, 'HI', '22') + Cell(61514, 'HI', '33') + Cell(61514, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20M/220n2;;HM2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10,A@~ph10/0 qP15I/0;;HI.33=10,A@~ph10/0 qP15I/0;;HDC.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61514, 'HDC', '33') + Cell(61514, 'HNX', '22') + Cell(61514, 'HNX', '33') + Cell(61514, 'HFL', '22') + Cell(61514, 'HFL', '33') + Cell(61514, 'CB2', '22') + Cell(61514, 'CB2', '33') + Cell(61514, 'CQ1', '22') + Cell(61514, 'CQ1', '33') + Cell(61514, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20,B@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A@210,n1~ph10/0 qc210/20 c220/20 P20B/220n2;;CB2.33=10,A@210,n1~ph10/0 qc210/20 c220/20 P20B/220n2;;CQ1.22=10,A~ph10/0 qc210/20 ;;CQ1.33=10,A~ph10/0 qc210/20 ;;CQ2.22=10,A@210,n1~ph10/0 qc210/20 c220/20 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61514, 'CQ2', '33') + Cell(61514, 'CP', '22') + Cell(61514, 'CP', '33') + Cell(61514, 'CD2', '22') + Cell(61514, 'CD2', '33') + Cell(61514, 'CM2', '22') + Cell(61514, 'CM2', '33') + Cell(61514, 'CI', '22') + Cell(61514, 'CI', '33') + Cell(61514, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A@210,n1~ph10/0 qc210/20 c220/20 ;;CP.22=10,A~ph10/0 qP20B/0;;CP.33=10,A~ph10/0 qP20B/0;;CD2.22=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;CD2.33=10,A@210,n1|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CM2.22=10,A@210,n1|220,M~ph10/0 qc210/20 c220/20 P20B/220M;;CM2.33=10,A@210,n1|220,M|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10,A@210,n1|215,I|220,n2~ph10/0 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10,A@210,n1|215,I|220,n2|230,n3~ph10/0 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61514, 'CDC', '33') + Cell(61514, 'CNX', '22') + Cell(61514, 'CNX', '33') + Cell(61514, 'CFL', '22') + Cell(61514, 'CFL', '33') + Cell(61514, 'CH2', '22') + Cell(61514, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10,A@220,n2~ph10/0 qc210/20 P20B/220n2;;CNX.33=10,A@220,n2|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CFL.22=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;CFL.33=10,A@210,n1|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CH2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;CH2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61515, 'N', '-') + Cell(61515, 'N', '-o') + Cell(61515, 'N', '-z') + Cell(61515, 'N', '0') + Cell(61515, 'N', '2') + Cell(61515, 'N', '00') + Cell(61515, 'N', '02') + Cell(61515, 'N', '20') + Cell(61515, 'N', '100') + Cell(61515, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61515, 'N', '212') + Cell(61515, 'HS1', '0') + Cell(61515, 'HS1', '1') + Cell(61515, 'HS1', '22') + Cell(61515, 'HS1', '302') + Cell(61515, 'HSA', '0') + Cell(61515, 'HSA', '1') + Cell(61515, 'HSA', '22') + Cell(61515, 'HSA', '302') + Cell(61515, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HS1.22=20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HS1.302=20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HSA.0=@~ph10/0 qP10A/0;;HSA.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HSA.302=@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HB1.0=~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61515, 'HB1', '1') + Cell(61515, 'HB1', '22') + Cell(61515, 'HB1', '302') + Cell(61515, 'CS1', '0') + Cell(61515, 'CS1', '1') + Cell(61515, 'CS1', '22') + Cell(61515, 'CS1', '302') + Cell(61515, 'CSA', '0') + Cell(61515, 'CSA', '1') + Cell(61515, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=110,n1~ph10/0 qc110/10 P10A/110n1;;HB1.22=110,n1~ph10/0 qc110/10 P10A/120n2;;HB1.302=110,n1~ph10/0 qc110/10 P10A/120n2;;CS1.0=10,A@~ph10/0 qP10A/0;;CS1.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A|20,B@~ph10/0 h20/0 qc210/20 P20B/220n2;;CS1.302=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;CSA.0=10,A@~ph10/0 qP10A/0;;CSA.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A|20,B@~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61515, 'CSA', '302') + Cell(61515, 'CB1', '0') + Cell(61515, 'CB1', '1') + Cell(61515, 'CB1', '22') + Cell(61515, 'CB1', '302') + Cell(61515, 'HB2', '22') + Cell(61515, 'HB2', '33') + Cell(61515, 'HQ1', '22') + Cell(61515, 'HQ1', '33') + Cell(61515, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;CB1.0=10,A@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 h20/0 qc210/20 P20B/210n1;;CB1.302=10,A|20,B|30,C~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;HB2.22=10,A|210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HB2.33=10,A|210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A~ph10/0 h20/0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61515, 'HQ2', '33') + Cell(61515, 'HP', '22') + Cell(61515, 'HP', '33') + Cell(61515, 'HD2', '22') + Cell(61515, 'HD2', '33') + Cell(61515, 'HM2', '22') + Cell(61515, 'HM2', '33') + Cell(61515, 'HI', '22') + Cell(61515, 'HI', '33') + Cell(61515, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A~ph10/0 h20/0 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HD2.33=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HM2.22=10,A|20,M@210,n1~ph10/0 h20/0 qc210/20 P20M/220n2;;HM2.33=10,A|20,M@210,n1~ph10/0 h20/0 qc210/20 P20M/220n2;;HI.22=10,A|15,I|20,B@210,n1~ph10/0 h15/0 h20/0 qc210/20 P20B/220n2;;HI.33=10,A|15,I|20,B@210,n1~ph10/0 h15/0 h20/0 qc210/20 P20B/220n2;;HDC.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61515, 'HDC', '33') + Cell(61515, 'HNX', '22') + Cell(61515, 'HNX', '33') + Cell(61515, 'HFL', '22') + Cell(61515, 'HFL', '33') + Cell(61515, 'CB2', '22') + Cell(61515, 'CB2', '33') + Cell(61515, 'CQ1', '22') + Cell(61515, 'CQ1', '33') + Cell(61515, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HNX.22=20,B@210,n1~ph10/0 qc210/20 P20B/220n2;;HNX.33=20,B@210,n1~ph10/0 qc210/20 P20B/220n2;;HFL.22=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HFL.33=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;CB2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CB2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CQ1.22=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ1.33=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61515, 'CQ2', '33') + Cell(61515, 'CP', '22') + Cell(61515, 'CP', '33') + Cell(61515, 'CD2', '22') + Cell(61515, 'CD2', '33') + Cell(61515, 'CM2', '22') + Cell(61515, 'CM2', '33') + Cell(61515, 'CI', '22') + Cell(61515, 'CI', '33') + Cell(61515, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CP.22=10,A|20,B~ph10/0 h20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 h20/0 qP20B/0;;CD2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CD2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/230n3;;CM2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220M;;CM2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220M;;CI.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/215I;;CI.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/215I;;CDC.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61515, 'CDC', '33') + Cell(61515, 'CNX', '22') + Cell(61515, 'CNX', '33') + Cell(61515, 'CFL', '22') + Cell(61515, 'CFL', '33') + Cell(61515, 'CH2', '22') + Cell(61515, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.22=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.33=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 P20B/230n3;;CFL.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CFL.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/230n3;;CH2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CH2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61516, 'N', '-') + Cell(61516, 'N', '-o') + Cell(61516, 'N', '-z') + Cell(61516, 'N', '0') + Cell(61516, 'N', '2') + Cell(61516, 'N', '00') + Cell(61516, 'N', '02') + Cell(61516, 'N', '20') + Cell(61516, 'N', '100') + Cell(61516, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61516, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61517, 'N', '-') + Cell(61517, 'N', '-o') + Cell(61517, 'N', '-z') + Cell(61517, 'N', '0') + Cell(61517, 'N', '2') + Cell(61517, 'N', '00') + Cell(61517, 'N', '02') + Cell(61517, 'N', '20') + Cell(61517, 'N', '100') + Cell(61517, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61517, 'N', '212') + Cell(61517, 'HS1', '0') + Cell(61517, 'HS1', '1') + Cell(61517, 'HS1', '22') + Cell(61517, 'HS1', '302') + Cell(61517, 'HSA', '0') + Cell(61517, 'HSA', '1') + Cell(61517, 'HSA', '22') + Cell(61517, 'HSA', '302') + Cell(61517, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HS1.22=20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HS1.302=20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HSA.0=@~ph10/0 qP10A/0;;HSA.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HSA.302=@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HB1.0=~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61517, 'HB1', '1') + Cell(61517, 'HB1', '22') + Cell(61517, 'HB1', '302') + Cell(61517, 'CS1', '0') + Cell(61517, 'CS1', '1') + Cell(61517, 'CS1', '22') + Cell(61517, 'CS1', '302') + Cell(61517, 'CSA', '0') + Cell(61517, 'CSA', '1') + Cell(61517, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=110,n1~ph10/0 qc110/10 P10A/110n1;;HB1.22=110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HB1.302=110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CS1.0=10,A@~ph10/0 qP10A/0;;CS1.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CS1.302=10,A|20,B|30,C@320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CSA.0=10,A@~ph10/0 qP10A/0;;CSA.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A|20,B@~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61517, 'CSA', '302') + Cell(61517, 'CB1', '0') + Cell(61517, 'CB1', '1') + Cell(61517, 'CB1', '22') + Cell(61517, 'CB1', '302') + Cell(61517, 'HB2', '22') + Cell(61517, 'HB2', '33') + Cell(61517, 'HQ1', '22') + Cell(61517, 'HQ1', '33') + Cell(61517, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CB1.0=10,A@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 h20/0 qc210/20 P20B/210n1;;CB1.302=10,A|20,B|30,C~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;HB2.22=10,A|210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HB2.33=10,A|210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A~ph10/0 h20/0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61517, 'HQ2', '33') + Cell(61517, 'HP', '22') + Cell(61517, 'HP', '33') + Cell(61517, 'HD2', '22') + Cell(61517, 'HD2', '33') + Cell(61517, 'HM2', '22') + Cell(61517, 'HM2', '33') + Cell(61517, 'HI', '22') + Cell(61517, 'HI', '33') + Cell(61517, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A~ph10/0 h20/0 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A|20,M@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20M/220n2;;HM2.33=10,A|20,M@210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10,A|15,I|20,B@210,n1|220,n2~ph10/0 h15/0 h20/0 qc210/20 c220/20 P20B/220n2;;HI.33=10,A|15,I|20,B@210,n1|220,n2|230,n3~ph10/0 h15/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HDC.22=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61517, 'HDC', '33') + Cell(61517, 'HNX', '22') + Cell(61517, 'HNX', '33') + Cell(61517, 'HFL', '22') + Cell(61517, 'HFL', '33') + Cell(61517, 'CB2', '22') + Cell(61517, 'CB2', '33') + Cell(61517, 'CQ1', '22') + Cell(61517, 'CQ1', '33') + Cell(61517, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A|20,B@210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20,B@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CB2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CQ1.22=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ1.33=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 c220/20 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61517, 'CQ2', '33') + Cell(61517, 'CP', '22') + Cell(61517, 'CP', '33') + Cell(61517, 'CD2', '22') + Cell(61517, 'CD2', '33') + Cell(61517, 'CM2', '22') + Cell(61517, 'CM2', '33') + Cell(61517, 'CI', '22') + Cell(61517, 'CI', '33') + Cell(61517, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 c220/20 ;;CP.22=10,A|20,B~ph10/0 h20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 h20/0 qP20B/0;;CD2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CD2.33=10,A|20,B@210,n1|230,n3~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CM2.22=10,A|20,B@210,n1|220,M~ph10/0 h20/0 qc210/20 c220/20 P20B/220M;;CM2.33=10,A|20,B@210,n1|220,M|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10,A|20,B@210,n1|215,I|220,n2~ph10/0 h20/0 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10,A|20,B@210,n1|215,I|220,n2|230,n3~ph10/0 h20/0 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61517, 'CDC', '33') + Cell(61517, 'CNX', '22') + Cell(61517, 'CNX', '33') + Cell(61517, 'CFL', '22') + Cell(61517, 'CFL', '33') + Cell(61517, 'CH2', '22') + Cell(61517, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A|20,B@210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.33=10,A|20,B@220,n2|230,n3~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CFL.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CFL.33=10,A|20,B@210,n1|230,n3~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CH2.22=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CH2.33=10,A|20,B@210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61518, 'N', '-') + Cell(61518, 'N', '-o') + Cell(61518, 'N', '-z') + Cell(61518, 'N', '0') + Cell(61518, 'N', '2') + Cell(61518, 'N', '00') + Cell(61518, 'N', '02') + Cell(61518, 'N', '20') + Cell(61518, 'N', '100') + Cell(61518, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61518, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61519, 'N', '-') + Cell(61519, 'N', '-o') + Cell(61519, 'N', '-z') + Cell(61519, 'N', '0') + Cell(61519, 'N', '2') + Cell(61519, 'N', '00') + Cell(61519, 'N', '02') + Cell(61519, 'N', '20') + Cell(61519, 'N', '100') + Cell(61519, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61519, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61520, 'N', '-') + Cell(61520, 'N', '-o') + Cell(61520, 'N', '-z') + Cell(61520, 'N', '0') + Cell(61520, 'N', '2') + Cell(61520, 'N', '00') + Cell(61520, 'N', '02') + Cell(61520, 'N', '20') + Cell(61520, 'N', '100') + Cell(61520, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61520, 'N', '212') + Cell(61520, 'HS1', '0') + Cell(61520, 'HS1', '1') + Cell(61520, 'HS1', '22') + Cell(61520, 'HS1', '302') + Cell(61520, 'HSA', '0') + Cell(61520, 'HSA', '1') + Cell(61520, 'HSA', '22') + Cell(61520, 'HSA', '302') + Cell(61520, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HS1.22=20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HS1.302=20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HSA.0=@~ph10/0 qP10A/0;;HSA.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HSA.302=@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HB1.0=~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61520, 'HB1', '1') + Cell(61520, 'HB1', '22') + Cell(61520, 'HB1', '302') + Cell(61520, 'CS1', '0') + Cell(61520, 'CS1', '1') + Cell(61520, 'CS1', '22') + Cell(61520, 'CS1', '302') + Cell(61520, 'CSA', '0') + Cell(61520, 'CSA', '1') + Cell(61520, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=110,n1~ph10/0 qc110/10 P10A/110n1;;HB1.22=110,n1~ph10/0 qc110/10 P10A/120n2;;HB1.302=110,n1~ph10/0 qc110/10 P10A/120n2;;CS1.0=10,A@~ph10/0 qP10A/0;;CS1.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A|20,B@~ph10/0 h20/0 qc210/20 P20B/220n2;;CS1.302=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;CSA.0=10,A@~ph10/0 qP10A/0;;CSA.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A|20,B@~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61520, 'CSA', '302') + Cell(61520, 'CB1', '0') + Cell(61520, 'CB1', '1') + Cell(61520, 'CB1', '22') + Cell(61520, 'CB1', '302') + Cell(61520, 'HB2', '22') + Cell(61520, 'HB2', '33') + Cell(61520, 'HQ1', '22') + Cell(61520, 'HQ1', '33') + Cell(61520, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;CB1.0=10,A@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 h20/0 qc210/20 P20B/210n1;;CB1.302=10,A|20,B|30,C~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;HB2.22=10,A|210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HB2.33=10,A|210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A~ph10/0 h20/0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61520, 'HQ2', '33') + Cell(61520, 'HP', '22') + Cell(61520, 'HP', '33') + Cell(61520, 'HD2', '22') + Cell(61520, 'HD2', '33') + Cell(61520, 'HM2', '22') + Cell(61520, 'HM2', '33') + Cell(61520, 'HI', '22') + Cell(61520, 'HI', '33') + Cell(61520, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A~ph10/0 h20/0 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HD2.33=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HM2.22=10,A|20,M@210,n1~ph10/0 h20/0 qc210/20 P20M/220n2;;HM2.33=10,A|20,M@210,n1~ph10/0 h20/0 qc210/20 P20M/220n2;;HI.22=10,A|15,I|20,B@210,n1~ph10/0 h15/0 h20/0 qc210/20 P20B/220n2;;HI.33=10,A|15,I|20,B@210,n1~ph10/0 h15/0 h20/0 qc210/20 P20B/220n2;;HDC.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61520, 'HDC', '33') + Cell(61520, 'HNX', '22') + Cell(61520, 'HNX', '33') + Cell(61520, 'HFL', '22') + Cell(61520, 'HFL', '33') + Cell(61520, 'CB2', '22') + Cell(61520, 'CB2', '33') + Cell(61520, 'CQ1', '22') + Cell(61520, 'CQ1', '33') + Cell(61520, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HNX.22=20,B@210,n1~ph10/0 qc210/20 P20B/220n2;;HNX.33=20,B@210,n1~ph10/0 qc210/20 P20B/220n2;;HFL.22=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HFL.33=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;CB2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CB2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CQ1.22=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ1.33=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61520, 'CQ2', '33') + Cell(61520, 'CP', '22') + Cell(61520, 'CP', '33') + Cell(61520, 'CD2', '22') + Cell(61520, 'CD2', '33') + Cell(61520, 'CM2', '22') + Cell(61520, 'CM2', '33') + Cell(61520, 'CI', '22') + Cell(61520, 'CI', '33') + Cell(61520, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CP.22=10,A|20,B~ph10/0 h20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 h20/0 qP20B/0;;CD2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CD2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/230n3;;CM2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220M;;CM2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220M;;CI.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/215I;;CI.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/215I;;CDC.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61520, 'CDC', '33') + Cell(61520, 'CNX', '22') + Cell(61520, 'CNX', '33') + Cell(61520, 'CFL', '22') + Cell(61520, 'CFL', '33') + Cell(61520, 'CH2', '22') + Cell(61520, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.22=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.33=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 P20B/230n3;;CFL.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CFL.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/230n3;;CH2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CH2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61521, 'N', '-') + Cell(61521, 'N', '-o') + Cell(61521, 'N', '-z') + Cell(61521, 'N', '0') + Cell(61521, 'N', '2') + Cell(61521, 'N', '00') + Cell(61521, 'N', '02') + Cell(61521, 'N', '20') + Cell(61521, 'N', '100') + Cell(61521, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61521, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61522, 'N', '-') + Cell(61522, 'N', '-o') + Cell(61522, 'N', '-z') + Cell(61522, 'N', '0') + Cell(61522, 'N', '2') + Cell(61522, 'N', '00') + Cell(61522, 'N', '02') + Cell(61522, 'N', '20') + Cell(61522, 'N', '100') + Cell(61522, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61522, 'N', '212') + Cell(61522, 'HS1', '0') + Cell(61522, 'HS1', '1') + Cell(61522, 'HS1', '22') + Cell(61522, 'HS1', '302') + Cell(61522, 'HSA', '0') + Cell(61522, 'HSA', '1') + Cell(61522, 'HSA', '22') + Cell(61522, 'HSA', '302') + Cell(61522, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HS1.22=20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HS1.302=20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HSA.0=@~ph10/0 qP10A/0;;HSA.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HSA.302=@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HB1.0=~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61522, 'HB1', '1') + Cell(61522, 'HB1', '22') + Cell(61522, 'HB1', '302') + Cell(61522, 'CS1', '0') + Cell(61522, 'CS1', '1') + Cell(61522, 'CS1', '22') + Cell(61522, 'CS1', '302') + Cell(61522, 'CSA', '0') + Cell(61522, 'CSA', '1') + Cell(61522, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=110,n1~ph10/0 qc110/10 P10A/110n1;;HB1.22=110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HB1.302=110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CS1.0=10,A@~ph10/0 qP10A/0;;CS1.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CS1.302=10,A|20,B|30,C@320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CSA.0=10,A@~ph10/0 qP10A/0;;CSA.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A|20,B@~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61522, 'CSA', '302') + Cell(61522, 'CB1', '0') + Cell(61522, 'CB1', '1') + Cell(61522, 'CB1', '22') + Cell(61522, 'CB1', '302') + Cell(61522, 'HB2', '22') + Cell(61522, 'HB2', '33') + Cell(61522, 'HQ1', '22') + Cell(61522, 'HQ1', '33') + Cell(61522, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CB1.0=10,A@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 h20/0 qc210/20 P20B/210n1;;CB1.302=10,A|20,B|30,C~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;HB2.22=10,A|210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HB2.33=10,A|210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A~ph10/0 h20/0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61522, 'HQ2', '33') + Cell(61522, 'HP', '22') + Cell(61522, 'HP', '33') + Cell(61522, 'HD2', '22') + Cell(61522, 'HD2', '33') + Cell(61522, 'HM2', '22') + Cell(61522, 'HM2', '33') + Cell(61522, 'HI', '22') + Cell(61522, 'HI', '33') + Cell(61522, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A~ph10/0 h20/0 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A|20,M@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20M/220n2;;HM2.33=10,A|20,M@210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10,A|15,I|20,B@210,n1|220,n2~ph10/0 h15/0 h20/0 qc210/20 c220/20 P20B/220n2;;HI.33=10,A|15,I|20,B@210,n1|220,n2|230,n3~ph10/0 h15/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HDC.22=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61522, 'HDC', '33') + Cell(61522, 'HNX', '22') + Cell(61522, 'HNX', '33') + Cell(61522, 'HFL', '22') + Cell(61522, 'HFL', '33') + Cell(61522, 'CB2', '22') + Cell(61522, 'CB2', '33') + Cell(61522, 'CQ1', '22') + Cell(61522, 'CQ1', '33') + Cell(61522, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A|20,B@210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20,B@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CB2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CQ1.22=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ1.33=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 c220/20 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61522, 'CQ2', '33') + Cell(61522, 'CP', '22') + Cell(61522, 'CP', '33') + Cell(61522, 'CD2', '22') + Cell(61522, 'CD2', '33') + Cell(61522, 'CM2', '22') + Cell(61522, 'CM2', '33') + Cell(61522, 'CI', '22') + Cell(61522, 'CI', '33') + Cell(61522, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 c220/20 ;;CP.22=10,A|20,B~ph10/0 h20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 h20/0 qP20B/0;;CD2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CD2.33=10,A|20,B@210,n1|230,n3~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CM2.22=10,A|20,B@210,n1|220,M~ph10/0 h20/0 qc210/20 c220/20 P20B/220M;;CM2.33=10,A|20,B@210,n1|220,M|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10,A|20,B@210,n1|215,I|220,n2~ph10/0 h20/0 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10,A|20,B@210,n1|215,I|220,n2|230,n3~ph10/0 h20/0 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61522, 'CDC', '33') + Cell(61522, 'CNX', '22') + Cell(61522, 'CNX', '33') + Cell(61522, 'CFL', '22') + Cell(61522, 'CFL', '33') + Cell(61522, 'CH2', '22') + Cell(61522, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A|20,B@210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.33=10,A|20,B@220,n2|230,n3~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CFL.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CFL.33=10,A|20,B@210,n1|230,n3~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CH2.22=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CH2.33=10,A|20,B@210,n1|220,n2|230,n3~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61523, 'N', '-') + Cell(61523, 'N', '-o') + Cell(61523, 'N', '-z') + Cell(61523, 'N', '0') + Cell(61523, 'N', '2') + Cell(61523, 'N', '00') + Cell(61523, 'N', '02') + Cell(61523, 'N', '20') + Cell(61523, 'N', '100') + Cell(61523, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1~ph10/0 qc210/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61523, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61524, 'N', '-') + Cell(61524, 'N', '-o') + Cell(61524, 'N', '-z') + Cell(61524, 'N', '0') + Cell(61524, 'N', '2') + Cell(61524, 'N', '00') + Cell(61524, 'N', '02') + Cell(61524, 'N', '20') + Cell(61524, 'N', '100') + Cell(61524, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1~ph10/0 qc210/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61524, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61525, 'N', '-') + Cell(61525, 'N', '-o') + Cell(61525, 'N', '-z') + Cell(61525, 'N', '0') + Cell(61525, 'N', '2') + Cell(61525, 'N', '00') + Cell(61525, 'N', '02') + Cell(61525, 'N', '20') + Cell(61525, 'N', '100') + Cell(61525, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61525, 'N', '212') + Cell(61525, 'HS1', '0') + Cell(61525, 'HS1', '1') + Cell(61525, 'HS1', '22') + Cell(61525, 'HS1', '302') + Cell(61525, 'HSA', '0') + Cell(61525, 'HSA', '1') + Cell(61525, 'HSA', '22') + Cell(61525, 'HSA', '302') + Cell(61525, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HS1.22=@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HS1.302=@~ph10/0 qP20B/0;;HSA.0=@~ph10/0 qP10A/0;;HSA.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HSA.302=@~ph10/0 qP20B/0;;HB1.0=~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61525, 'HB1', '1') + Cell(61525, 'HB1', '22') + Cell(61525, 'HB1', '302') + Cell(61525, 'CS1', '0') + Cell(61525, 'CS1', '1') + Cell(61525, 'CS1', '22') + Cell(61525, 'CS1', '302') + Cell(61525, 'CSA', '0') + Cell(61525, 'CSA', '1') + Cell(61525, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=110,n1~ph10/0 qc110/10 P10A/110n1;;HB1.22=110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HB1.302=110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CS1.0=10,A@~ph10/0 qP10A/0;;CS1.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A@220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;CS1.302=10,A@~ph10/0 qP20B/0;;CSA.0=10,A@~ph10/0 qP10A/0;;CSA.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A@~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61525, 'CSA', '302') + Cell(61525, 'CB1', '0') + Cell(61525, 'CB1', '1') + Cell(61525, 'CB1', '22') + Cell(61525, 'CB1', '302') + Cell(61525, 'HB2', '22') + Cell(61525, 'HB2', '33') + Cell(61525, 'HQ1', '22') + Cell(61525, 'HQ1', '33') + Cell(61525, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A@~ph10/0 qP20B/0;;CB1.0=10,A@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A~ph10/0 qc210/20 P20B/210n1;;CB1.302=10,A@~ph10/0 qP20B/0;;HB2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HB2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61525, 'HQ2', '33') + Cell(61525, 'HP', '22') + Cell(61525, 'HP', '33') + Cell(61525, 'HD2', '22') + Cell(61525, 'HD2', '33') + Cell(61525, 'HM2', '22') + Cell(61525, 'HM2', '33') + Cell(61525, 'HI', '22') + Cell(61525, 'HI', '33') + Cell(61525, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20M/220n2;;HM2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10,A@~ph10/0 qP15I/0;;HI.33=10,A@~ph10/0 qP15I/0;;HDC.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61525, 'HDC', '33') + Cell(61525, 'HNX', '22') + Cell(61525, 'HNX', '33') + Cell(61525, 'HFL', '22') + Cell(61525, 'HFL', '33') + Cell(61525, 'CB2', '22') + Cell(61525, 'CB2', '33') + Cell(61525, 'CQ1', '22') + Cell(61525, 'CQ1', '33') + Cell(61525, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20,B@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A@110,n1|120,n2|130,n3~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A@210,n1~ph10/0 qc210/20 c220/20 P20B/220n2;;CB2.33=10,A@210,n1~ph10/0 qc210/20 c220/20 P20B/220n2;;CQ1.22=10,A~ph10/0 qc210/20 ;;CQ1.33=10,A~ph10/0 qc210/20 ;;CQ2.22=10,A@210,n1~ph10/0 qc210/20 c220/20 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61525, 'CQ2', '33') + Cell(61525, 'CP', '22') + Cell(61525, 'CP', '33') + Cell(61525, 'CD2', '22') + Cell(61525, 'CD2', '33') + Cell(61525, 'CM2', '22') + Cell(61525, 'CM2', '33') + Cell(61525, 'CI', '22') + Cell(61525, 'CI', '33') + Cell(61525, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A@210,n1~ph10/0 qc210/20 c220/20 ;;CP.22=10,A~ph10/0 qP20B/0;;CP.33=10,A~ph10/0 qP20B/0;;CD2.22=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;CD2.33=10,A@210,n1|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CM2.22=10,A@210,n1|220,M~ph10/0 qc210/20 c220/20 P20B/220M;;CM2.33=10,A@210,n1|220,M|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10,A@210,n1|215,I|220,n2~ph10/0 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10,A@210,n1|215,I|220,n2|230,n3~ph10/0 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61525, 'CDC', '33') + Cell(61525, 'CNX', '22') + Cell(61525, 'CNX', '33') + Cell(61525, 'CFL', '22') + Cell(61525, 'CFL', '33') + Cell(61525, 'CH2', '22') + Cell(61525, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10,A@220,n2~ph10/0 qc210/20 P20B/220n2;;CNX.33=10,A@220,n2|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CFL.22=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;CFL.33=10,A@210,n1|230,n3~ph10/0 qc210/20 c230/20 P20B/230n3;;CH2.22=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;CH2.33=10,A@210,n1|220,n2|230,n3~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61526, 'N', '-') + Cell(61526, 'N', '-o') + Cell(61526, 'N', '-z') + Cell(61526, 'N', '0') + Cell(61526, 'N', '2') + Cell(61526, 'N', '00') + Cell(61526, 'N', '02') + Cell(61526, 'N', '20') + Cell(61526, 'N', '100') + Cell(61526, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61526, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61527, 'N', '-') + Cell(61527, 'N', '-o') + Cell(61527, 'N', '-z') + Cell(61527, 'N', '0') + Cell(61527, 'N', '2') + Cell(61527, 'N', '00') + Cell(61527, 'N', '02') + Cell(61527, 'N', '20') + Cell(61527, 'N', '100') + Cell(61527, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1~ph10/0 qc210/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinOnce_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61527, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61528, 'N', '-') + Cell(61528, 'N', '-o') + Cell(61528, 'N', '-z') + Cell(61528, 'N', '0') + Cell(61528, 'N', '2') + Cell(61528, 'N', '00') + Cell(61528, 'N', '02') + Cell(61528, 'N', '20') + Cell(61528, 'N', '100') + Cell(61528, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1~ph10/0 qc210/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinOnce_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61528, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61529, 'N', '-') + Cell(61529, 'N', '-o') + Cell(61529, 'N', '-z') + Cell(61529, 'N', '0') + Cell(61529, 'N', '2') + Cell(61529, 'N', '00') + Cell(61529, 'N', '02') + Cell(61529, 'N', '20') + Cell(61529, 'N', '100') + Cell(61529, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61529, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61530, 'N', '-') + Cell(61530, 'N', '-o') + Cell(61530, 'N', '-z') + Cell(61530, 'N', '0') + Cell(61530, 'N', '2') + Cell(61530, 'N', '00') + Cell(61530, 'N', '02') + Cell(61530, 'N', '20') + Cell(61530, 'N', '100') + Cell(61530, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A@~ph10/0 qP20B/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A@~ph10/0 qP20B/0;;N.100=10,A@~ph10/0 qP20B/0;;N.001=10,A@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61530, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61531, 'N', '-') + Cell(61531, 'N', '-o') + Cell(61531, 'N', '-z') + Cell(61531, 'N', '0') + Cell(61531, 'N', '2') + Cell(61531, 'N', '00') + Cell(61531, 'N', '02') + Cell(61531, 'N', '20') + Cell(61531, 'N', '100') + Cell(61531, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61531, 'N', '212') + Cell(61531, 'HS1', '0') + Cell(61531, 'HS1', '1') + Cell(61531, 'HS1', '22') + Cell(61531, 'HS1', '302') + Cell(61531, 'HSA', '0') + Cell(61531, 'HSA', '1') + Cell(61531, 'HSA', '22') + Cell(61531, 'HSA', '302') + Cell(61531, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HS1.22=20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HS1.302=20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HSA.0=@~ph10/0 qP10A/0;;HSA.1=@110,n1~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HSA.302=@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;HB1.0=~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61531, 'HB1', '1') + Cell(61531, 'HB1', '22') + Cell(61531, 'HB1', '302') + Cell(61531, 'CS1', '0') + Cell(61531, 'CS1', '1') + Cell(61531, 'CS1', '22') + Cell(61531, 'CS1', '302') + Cell(61531, 'CSA', '0') + Cell(61531, 'CSA', '1') + Cell(61531, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=110,n1~ph10/0 qc110/10 P10A/110n1;;HB1.22=110,n1~ph10/0 qc110/10 P10A/120n2;;HB1.302=110,n1~ph10/0 qc110/10 P10A/120n2;;CS1.0=10,A@~ph10/0 qP10A/0;;CS1.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A|20,B@~ph10/0 h20/0 qc210/20 P20B/220n2;;CS1.302=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;CSA.0=10,A@~ph10/0 qP10A/0;;CSA.1=10,A@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A|20,B@~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61531, 'CSA', '302') + Cell(61531, 'CB1', '0') + Cell(61531, 'CB1', '1') + Cell(61531, 'CB1', '22') + Cell(61531, 'CB1', '302') + Cell(61531, 'HB2', '22') + Cell(61531, 'HB2', '33') + Cell(61531, 'HQ1', '22') + Cell(61531, 'HQ1', '33') + Cell(61531, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;CB1.0=10,A@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 h20/0 qc210/20 P20B/210n1;;CB1.302=10,A|20,B|30,C~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;HB2.22=10,A|210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HB2.33=10,A|210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A~ph10/0 h20/0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61531, 'HQ2', '33') + Cell(61531, 'HP', '22') + Cell(61531, 'HP', '33') + Cell(61531, 'HD2', '22') + Cell(61531, 'HD2', '33') + Cell(61531, 'HM2', '22') + Cell(61531, 'HM2', '33') + Cell(61531, 'HI', '22') + Cell(61531, 'HI', '33') + Cell(61531, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A~ph10/0 h20/0 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HD2.33=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HM2.22=10,A|20,M@210,n1~ph10/0 h20/0 qc210/20 P20M/220n2;;HM2.33=10,A|20,M@210,n1~ph10/0 h20/0 qc210/20 P20M/220n2;;HI.22=10,A|15,I|20,B@210,n1~ph10/0 h15/0 h20/0 qc210/20 P20B/220n2;;HI.33=10,A|15,I|20,B@210,n1~ph10/0 h15/0 h20/0 qc210/20 P20B/220n2;;HDC.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61531, 'HDC', '33') + Cell(61531, 'HNX', '22') + Cell(61531, 'HNX', '33') + Cell(61531, 'HFL', '22') + Cell(61531, 'HFL', '33') + Cell(61531, 'CB2', '22') + Cell(61531, 'CB2', '33') + Cell(61531, 'CQ1', '22') + Cell(61531, 'CQ1', '33') + Cell(61531, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;HNX.22=20,B@210,n1~ph10/0 qc210/20 P20B/220n2;;HNX.33=20,B@210,n1~ph10/0 qc210/20 P20B/220n2;;HFL.22=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;HFL.33=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;CB2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CB2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CQ1.22=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ1.33=10,A|20,B~ph10/0 h20/0 qc210/20 ;;CQ2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61531, 'CQ2', '33') + Cell(61531, 'CP', '22') + Cell(61531, 'CP', '33') + Cell(61531, 'CD2', '22') + Cell(61531, 'CD2', '33') + Cell(61531, 'CM2', '22') + Cell(61531, 'CM2', '33') + Cell(61531, 'CI', '22') + Cell(61531, 'CI', '33') + Cell(61531, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CP.22=10,A|20,B~ph10/0 h20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 h20/0 qP20B/0;;CD2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CD2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/230n3;;CM2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220M;;CM2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220M;;CI.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/215I;;CI.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/215I;;CDC.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61531, 'CDC', '33') + Cell(61531, 'CNX', '22') + Cell(61531, 'CNX', '33') + Cell(61531, 'CFL', '22') + Cell(61531, 'CFL', '33') + Cell(61531, 'CH2', '22') + Cell(61531, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.22=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.33=10,A|20,B@220,n2~ph10/0 h20/0 qc210/20 P20B/230n3;;CFL.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/210n1;;CFL.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/230n3;;CH2.22=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;CH2.33=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61532, 'N', '-') + Cell(61532, 'N', '-o') + Cell(61532, 'N', '-z') + Cell(61532, 'N', '0') + Cell(61532, 'N', '2') + Cell(61532, 'N', '00') + Cell(61532, 'N', '02') + Cell(61532, 'N', '20') + Cell(61532, 'N', '100') + Cell(61532, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61532, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61533, 'N', '-') + Cell(61533, 'N', '-o') + Cell(61533, 'N', '-z') + Cell(61533, 'N', '0') + Cell(61533, 'N', '2') + Cell(61533, 'N', '00') + Cell(61533, 'N', '02') + Cell(61533, 'N', '20') + Cell(61533, 'N', '100') + Cell(61533, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61533, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61534, 'N', '-') + Cell(61534, 'N', '-o') + Cell(61534, 'N', '-z') + Cell(61534, 'N', '0') + Cell(61534, 'N', '2') + Cell(61534, 'N', '00') + Cell(61534, 'N', '02') + Cell(61534, 'N', '20') + Cell(61534, 'N', '100') + Cell(61534, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61534, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61535, 'N', '-') + Cell(61535, 'N', '-o') + Cell(61535, 'N', '-z') + Cell(61535, 'N', '0') + Cell(61535, 'N', '2') + Cell(61535, 'N', '00') + Cell(61535, 'N', '02') + Cell(61535, 'N', '20') + Cell(61535, 'N', '100') + Cell(61535, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61535, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61536, 'N', '-') + Cell(61536, 'N', '-o') + Cell(61536, 'N', '-z') + Cell(61536, 'N', '0') + Cell(61536, 'N', '2') + Cell(61536, 'N', '00') + Cell(61536, 'N', '02') + Cell(61536, 'N', '20') + Cell(61536, 'N', '100') + Cell(61536, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1~pqc110/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1~ph10/0 qc110/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1~ph10/0 h20/0 qc210/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61536, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61537, 'N', '-') + Cell(61537, 'N', '-o') + Cell(61537, 'N', '-z') + Cell(61537, 'N', '0') + Cell(61537, 'N', '2') + Cell(61537, 'N', '00') + Cell(61537, 'N', '02') + Cell(61537, 'N', '20') + Cell(61537, 'N', '100') + Cell(61537, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61537, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61538, 'N', '-') + Cell(61538, 'N', '-o') + Cell(61538, 'N', '-z') + Cell(61538, 'N', '0') + Cell(61538, 'N', '2') + Cell(61538, 'N', '00') + Cell(61538, 'N', '02') + Cell(61538, 'N', '20') + Cell(61538, 'N', '100') + Cell(61538, 'N', '001'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-o=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.2=10,A@110,n1|120,n2~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A|20,B@~ph10/0 h20/0 qP20B/0;;N.100=10,A|20,B|30,C@~ph10/0 h20/0 h30/0 qP30C/0;;N.001=10,A|20,B|30,C@310,n1~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61538, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Mixed_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61539, 'N', '-') + Cell(61539, 'N', '-z') + Cell(61539, 'N', '0') + Cell(61539, 'N', '02') + Cell(61539, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Mixed_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61540, 'N', '-') + Cell(61540, 'N', '-z') + Cell(61540, 'N', '0') + Cell(61540, 'N', '02') + Cell(61540, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A@210,n1~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Mixed_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61541, 'N', '-') + Cell(61541, 'N', '-z') + Cell(61541, 'N', '0') + Cell(61541, 'N', '02') + Cell(61541, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_VariableText_Mixed_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61542, 'N', '-') + Cell(61542, 'N', '-z') + Cell(61542, 'N', '0') + Cell(61542, 'N', '02') + Cell(61542, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A|20,B|30,C@310,n1|320,n2~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61543, 'N', '-') + Cell(61543, 'N', '-z') + Cell(61543, 'N', '0') + Cell(61543, 'N', '02') + Cell(61543, 'N', '212') + Cell(61543, 'HS1', '0') + Cell(61543, 'HS1', '1') + Cell(61543, 'HS1', '22') + Cell(61543, 'HS1', '302') + Cell(61543, 'HSA', '0'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110  n1  |120  n2  ~pqc110/0 c120/0 P0/120n2;;N.0=10   A   @~ph10/0 qP10A/0;;N.02=10   A   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10   A   @210  n1  ~ph10/0 qc210/20 P20B/210n1;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110  n1  ~ph10/0 qc110/10 P10A/110n1;;HS1.22=@210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;HS1.302=@~ph10/0 qP20B/0;;HSA.0=@~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61543, 'HSA', '1') + Cell(61543, 'HSA', '22') + Cell(61543, 'HSA', '302') + Cell(61543, 'HB1', '0') + Cell(61543, 'HB1', '1') + Cell(61543, 'HB1', '22') + Cell(61543, 'HB1', '302') + Cell(61543, 'CS1', '0') + Cell(61543, 'CS1', '1') + Cell(61543, 'CS1', '22'));
        Observer.Expect('cells', 'HSA.1=@110  n1  ~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;HSA.302=@~ph10/0 qP20B/0;;HB1.0=~ph10/0 qP10A/0;;HB1.1=110  n1  ~ph10/0 qc110/10 P10A/110n1;;HB1.22=110  n1  |120  n2  ~ph10/0 qc110/10 c120/10 P10A/120n2;;HB1.302=110  n1  |120  n2  |130  n3  ~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CS1.0=10   A   @~ph10/0 qP10A/0;;CS1.1=10   A   @~ph10/0 qc110/10 P10A/110n1;;CS1.22=10   A   @220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61543, 'CS1', '302') + Cell(61543, 'CSA', '0') + Cell(61543, 'CSA', '1') + Cell(61543, 'CSA', '22') + Cell(61543, 'CSA', '302') + Cell(61543, 'CB1', '0') + Cell(61543, 'CB1', '1') + Cell(61543, 'CB1', '22') + Cell(61543, 'CB1', '302') + Cell(61543, 'HB2', '22'));
        Observer.Expect('cells', 'CS1.302=10   A   @~ph10/0 qP20B/0;;CSA.0=10   A   @~ph10/0 qP10A/0;;CSA.1=10   A   @~ph10/0 qc110/10 P10A/110n1;;CSA.22=10   A   @~ph10/0 qc210/20 c220/20 P20B/220n2;;CSA.302=10   A   @~ph10/0 qP20B/0;;CB1.0=10   A   @~ph10/0 qP10A/0;;CB1.1=10   A   ~ph10/0 qc110/10 P10A/110n1;;CB1.22=10   A   ~ph10/0 qc210/20 P20B/210n1;;CB1.302=10   A   @~ph10/0 qP20B/0;;HB2.22=10   A   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61543, 'HB2', '33') + Cell(61543, 'HQ1', '22') + Cell(61543, 'HQ1', '33') + Cell(61543, 'HQ2', '22') + Cell(61543, 'HQ2', '33') + Cell(61543, 'HP', '22') + Cell(61543, 'HP', '33') + Cell(61543, 'HD2', '22') + Cell(61543, 'HD2', '33') + Cell(61543, 'HM2', '22'));
        Observer.Expect('cells', 'HB2.33=10   A   @210  n1  |220  n2  |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10   A   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;HQ2.33=10   A   @210  n1  |220  n2  |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10   A   @110  n1  |120  n2  ~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10   A   @110  n1  |120  n2  |130  n3  ~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10   A   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20M/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61543, 'HM2', '33') + Cell(61543, 'HI', '22') + Cell(61543, 'HI', '33') + Cell(61543, 'HDC', '22') + Cell(61543, 'HDC', '33') + Cell(61543, 'HNX', '22') + Cell(61543, 'HNX', '33') + Cell(61543, 'HFL', '22') + Cell(61543, 'HFL', '33') + Cell(61543, 'CB2', '22'));
        Observer.Expect('cells', 'HM2.33=10   A   @210  n1  |220  n2  |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10   A   @~ph10/0 qP15I/0;;HI.33=10   A   @~ph10/0 qP15I/0;;HDC.22=10   A   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;HDC.33=10   A   @210  n1  |220  n2  |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20   B   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20   B   @210  n1  |220  n2  |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10   A   @110  n1  |120  n2  ~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10   A   @110  n1  |120  n2  |130  n3  ~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10   A   @210  n1  ~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61543, 'CB2', '33') + Cell(61543, 'CQ1', '22') + Cell(61543, 'CQ1', '33') + Cell(61543, 'CQ2', '22') + Cell(61543, 'CQ2', '33') + Cell(61543, 'CP', '22') + Cell(61543, 'CP', '33') + Cell(61543, 'CD2', '22') + Cell(61543, 'CD2', '33') + Cell(61543, 'CM2', '22'));
        Observer.Expect('cells', 'CB2.33=10   A   @210  n1  ~ph10/0 qc210/20 c220/20 P20B/220n2;;CQ1.22=10   A   ~ph10/0 qc210/20 ;;CQ1.33=10   A   ~ph10/0 qc210/20 ;;CQ2.22=10   A   @210  n1  ~ph10/0 qc210/20 c220/20 ;;CQ2.33=10   A   @210  n1  ~ph10/0 qc210/20 c220/20 ;;CP.22=10   A   ~ph10/0 qP20B/0;;CP.33=10   A   ~ph10/0 qP20B/0;;CD2.22=10   A   @210  n1  ~ph10/0 qc210/20 P20B/210n1;;CD2.33=10   A   @210  n1  |230  n3  ~ph10/0 qc210/20 c230/20 P20B/230n3;;CM2.22=10   A   @210  n1  |220  M   ~ph10/0 qc210/20 c220/20 P20B/220M;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61543, 'CM2', '33') + Cell(61543, 'CI', '22') + Cell(61543, 'CI', '33') + Cell(61543, 'CDC', '22') + Cell(61543, 'CDC', '33') + Cell(61543, 'CNX', '22') + Cell(61543, 'CNX', '33') + Cell(61543, 'CFL', '22') + Cell(61543, 'CFL', '33') + Cell(61543, 'CH2', '22'));
        Observer.Expect('cells', 'CM2.33=10   A   @210  n1  |220  M   |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10   A   @210  n1  |215  I   |220  n2  ~ph10/0 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10   A   @210  n1  |215  I   |220  n2  |230  n3  ~ph10/0 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10   A   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;CDC.33=10   A   @210  n1  |220  n2  |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10   A   @220  n2  ~ph10/0 qc210/20 P20B/220n2;;CNX.33=10   A   @220  n2  |230  n3  ~ph10/0 qc210/20 c230/20 P20B/230n3;;CFL.22=10   A   @210  n1  ~ph10/0 qc210/20 P20B/210n1;;CFL.33=10   A   @210  n1  |230  n3  ~ph10/0 qc210/20 c230/20 P20B/230n3;;CH2.22=10   A   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61543, 'CH2', '33'));
        Observer.Expect('cells', 'CH2.33=10   A   @210  n1  |220  n2  |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61544, 'N', '-') + Cell(61544, 'N', '-z') + Cell(61544, 'N', '0') + Cell(61544, 'N', '02') + Cell(61544, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110  n1  |120  n2  ~pqc110/0 c120/0 P0/120n2;;N.0=10   A   @~ph10/0 qP10A/0;;N.02=10   A   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10   A   @210  n1  ~ph10/0 qc210/20 P20B/210n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61545, 'N', '-') + Cell(61545, 'N', '-z') + Cell(61545, 'N', '0') + Cell(61545, 'N', '02') + Cell(61545, 'N', '212') + Cell(61545, 'HS1', '0') + Cell(61545, 'HS1', '1') + Cell(61545, 'HS1', '22') + Cell(61545, 'HS1', '302') + Cell(61545, 'HSA', '0'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110  n1  |120  n2  ~pqc110/0 c120/0 P0/120n2;;N.0=10   A   @~ph10/0 qP10A/0;;N.02=10   A   |20   B   @210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10   A   |20   B   |30   C   @310  n1  |320  n2  ~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HS1.0=@~ph10/0 qP10A/0;;HS1.1=@110  n1  ~ph10/0 qc110/10 P10A/110n1;;HS1.22=20   B   @210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HS1.302=20   B   |30   C   @310  n1  |320  n2  ~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HSA.0=@~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61545, 'HSA', '1') + Cell(61545, 'HSA', '22') + Cell(61545, 'HSA', '302') + Cell(61545, 'HB1', '0') + Cell(61545, 'HB1', '1') + Cell(61545, 'HB1', '22') + Cell(61545, 'HB1', '302') + Cell(61545, 'CS1', '0') + Cell(61545, 'CS1', '1') + Cell(61545, 'CS1', '22'));
        Observer.Expect('cells', 'HSA.1=@110  n1  ~ph10/0 qc110/10 P10A/110n1;;HSA.22=@210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HSA.302=@310  n1  |320  n2  ~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;HB1.0=~ph10/0 qP10A/0;;HB1.1=110  n1  ~ph10/0 qc110/10 P10A/110n1;;HB1.22=110  n1  |120  n2  ~ph10/0 qc110/10 c120/10 P10A/120n2;;HB1.302=110  n1  |120  n2  |130  n3  ~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CS1.0=10   A   @~ph10/0 qP10A/0;;CS1.1=10   A   @~ph10/0 qc110/10 P10A/110n1;;CS1.22=10   A   |20   B   @220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61545, 'CS1', '302') + Cell(61545, 'CSA', '0') + Cell(61545, 'CSA', '1') + Cell(61545, 'CSA', '22') + Cell(61545, 'CSA', '302') + Cell(61545, 'CB1', '0') + Cell(61545, 'CB1', '1') + Cell(61545, 'CB1', '22') + Cell(61545, 'CB1', '302') + Cell(61545, 'HB2', '22'));
        Observer.Expect('cells', 'CS1.302=10   A   |20   B   |30   C   @320  n2  ~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CSA.0=10   A   @~ph10/0 qP10A/0;;CSA.1=10   A   @~ph10/0 qc110/10 P10A/110n1;;CSA.22=10   A   |20   B   @~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CSA.302=10   A   |20   B   |30   C   @~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CB1.0=10   A   @~ph10/0 qP10A/0;;CB1.1=10   A   ~ph10/0 qc110/10 P10A/110n1;;CB1.22=10   A   |20   B   ~ph10/0 h20/0 qc210/20 P20B/210n1;;CB1.302=10   A   |20   B   |30   C   ~ph10/0 h20/0 h30/0 qc310/30 P30C/310n1;;HB2.22=10   A   |210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61545, 'HB2', '33') + Cell(61545, 'HQ1', '22') + Cell(61545, 'HQ1', '33') + Cell(61545, 'HQ2', '22') + Cell(61545, 'HQ2', '33') + Cell(61545, 'HP', '22') + Cell(61545, 'HP', '33') + Cell(61545, 'HD2', '22') + Cell(61545, 'HD2', '33') + Cell(61545, 'HM2', '22'));
        Observer.Expect('cells', 'HB2.33=10   A   |210  n1  |220  n2  |230  n3  ~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10   A   ~ph10/0 h20/0 ;;HQ2.33=10   A   ~ph10/0 h20/0 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10   A   @110  n1  |120  n2  ~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10   A   @110  n1  |120  n2  |130  n3  ~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10   A   |20   M   @210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20M/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61545, 'HM2', '33') + Cell(61545, 'HI', '22') + Cell(61545, 'HI', '33') + Cell(61545, 'HDC', '22') + Cell(61545, 'HDC', '33') + Cell(61545, 'HNX', '22') + Cell(61545, 'HNX', '33') + Cell(61545, 'HFL', '22') + Cell(61545, 'HFL', '33') + Cell(61545, 'CB2', '22'));
        Observer.Expect('cells', 'HM2.33=10   A   |20   M   @210  n1  |220  n2  |230  n3  ~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10   A   |15   I   |20   B   @210  n1  |220  n2  ~ph10/0 h15/0 h20/0 qc210/20 c220/20 P20B/220n2;;HI.33=10   A   |15   I   |20   B   @210  n1  |220  n2  |230  n3  ~ph10/0 h15/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HDC.22=10   A   |20   B   @210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HDC.33=10   A   |20   B   @210  n1  |220  n2  |230  n3  ~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20   B   @210  n1  |220  n2  ~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20   B   @210  n1  |220  n2  |230  n3  ~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10   A   @110  n1  |120  n2  ~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10   A   @110  n1  |120  n2  |130  n3  ~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10   A   |20   B   @210  n1  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61545, 'CB2', '33') + Cell(61545, 'CQ1', '22') + Cell(61545, 'CQ1', '33') + Cell(61545, 'CQ2', '22') + Cell(61545, 'CQ2', '33') + Cell(61545, 'CP', '22') + Cell(61545, 'CP', '33') + Cell(61545, 'CD2', '22') + Cell(61545, 'CD2', '33') + Cell(61545, 'CM2', '22'));
        Observer.Expect('cells', 'CB2.33=10   A   |20   B   @210  n1  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CQ1.22=10   A   |20   B   ~ph10/0 h20/0 qc210/20 ;;CQ1.33=10   A   |20   B   ~ph10/0 h20/0 qc210/20 ;;CQ2.22=10   A   |20   B   @210  n1  ~ph10/0 h20/0 qc210/20 c220/20 ;;CQ2.33=10   A   |20   B   @210  n1  ~ph10/0 h20/0 qc210/20 c220/20 ;;CP.22=10   A   |20   B   ~ph10/0 h20/0 qP20B/0;;CP.33=10   A   |20   B   ~ph10/0 h20/0 qP20B/0;;CD2.22=10   A   |20   B   @210  n1  ~ph10/0 h20/0 qc210/20 P20B/210n1;;CD2.33=10   A   |20   B   @210  n1  |230  n3  ~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CM2.22=10   A   |20   B   @210  n1  |220  M   ~ph10/0 h20/0 qc210/20 c220/20 P20B/220M;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61545, 'CM2', '33') + Cell(61545, 'CI', '22') + Cell(61545, 'CI', '33') + Cell(61545, 'CDC', '22') + Cell(61545, 'CDC', '33') + Cell(61545, 'CNX', '22') + Cell(61545, 'CNX', '33') + Cell(61545, 'CFL', '22') + Cell(61545, 'CFL', '33') + Cell(61545, 'CH2', '22'));
        Observer.Expect('cells', 'CM2.33=10   A   |20   B   @210  n1  |220  M   |230  n3  ~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10   A   |20   B   @210  n1  |215  I   |220  n2  ~ph10/0 h20/0 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10   A   |20   B   @210  n1  |215  I   |220  n2  |230  n3  ~ph10/0 h20/0 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10   A   |20   B   @210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CDC.33=10   A   |20   B   @210  n1  |220  n2  |230  n3  ~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10   A   |20   B   @220  n2  ~ph10/0 h20/0 qc210/20 P20B/220n2;;CNX.33=10   A   |20   B   @220  n2  |230  n3  ~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CFL.22=10   A   |20   B   @210  n1  ~ph10/0 h20/0 qc210/20 P20B/210n1;;CFL.33=10   A   |20   B   @210  n1  |230  n3  ~ph10/0 h20/0 qc210/20 c230/20 P20B/230n3;;CH2.22=10   A   |20   B   @210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61545, 'CH2', '33'));
        Observer.Expect('cells', 'CH2.33=10   A   |20   B   @210  n1  |220  n2  |230  n3  ~ph10/0 h20/0 qc210/20 c220/20 c230/20 P20B/230n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure LinkedPair_FixedText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61546, 'N', '-') + Cell(61546, 'N', '-z') + Cell(61546, 'N', '0') + Cell(61546, 'N', '02') + Cell(61546, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110  n1  |120  n2  ~pqc110/0 c120/0 P0/120n2;;N.0=10   A   @~ph10/0 qP10A/0;;N.02=10   A   |20   B   @210  n1  |220  n2  ~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10   A   |20   B   |30   C   @310  n1  |320  n2  ~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61547, 'N', '-') + Cell(61547, 'N', '-z') + Cell(61547, 'N', '0') + Cell(61547, 'N', '02') + Cell(61547, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 qc110/20 c120/20 c210/20 c310/20 c320/20 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61548, 'N', '-') + Cell(61548, 'N', '-z') + Cell(61548, 'N', '0') + Cell(61548, 'N', '02') + Cell(61548, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 qc110/20 c120/20 c210/20 c310/20 c320/20 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61549, 'N', '-') + Cell(61549, 'N', '-z') + Cell(61549, 'N', '0') + Cell(61549, 'N', '02') + Cell(61549, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A|20,B|30,C@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 h20/0 h30/0 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61550, 'N', '-') + Cell(61550, 'N', '-z') + Cell(61550, 'N', '0') + Cell(61550, 'N', '02') + Cell(61550, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A|20,B|30,C@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 h20/0 h30/0 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61551, 'N', '-') + Cell(61551, 'N', '-z') + Cell(61551, 'N', '0') + Cell(61551, 'N', '02') + Cell(61551, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 qc110/20 c120/20 c210/20 c310/20 c320/20 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61552, 'N', '-') + Cell(61552, 'N', '-z') + Cell(61552, 'N', '0') + Cell(61552, 'N', '02') + Cell(61552, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 qc110/20 c120/20 c210/20 c310/20 c320/20 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61553, 'N', '-') + Cell(61553, 'N', '-z') + Cell(61553, 'N', '0') + Cell(61553, 'N', '02') + Cell(61553, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A|20,B|30,C@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 h20/0 h30/0 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61554, 'N', '-') + Cell(61554, 'N', '-z') + Cell(61554, 'N', '0') + Cell(61554, 'N', '02') + Cell(61554, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A|20,B|30,C@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 h20/0 h30/0 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Mixed_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61555, 'N', '-') + Cell(61555, 'N', '-z') + Cell(61555, 'N', '0') + Cell(61555, 'N', '02') + Cell(61555, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 qc110/20 c120/20 c210/20 c310/20 c320/20 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Mixed_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61556, 'N', '-') + Cell(61556, 'N', '-z') + Cell(61556, 'N', '0') + Cell(61556, 'N', '02') + Cell(61556, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A@210,n1|220,n2~ph10/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 qc110/20 c120/20 c210/20 c310/20 c320/20 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Mixed_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61557, 'N', '-') + Cell(61557, 'N', '-z') + Cell(61557, 'N', '0') + Cell(61557, 'N', '02') + Cell(61557, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A|20,B|30,C@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 h20/0 h30/0 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure UnlinkedPair_VariableText_Mixed_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61558, 'N', '-') + Cell(61558, 'N', '-z') + Cell(61558, 'N', '0') + Cell(61558, 'N', '02') + Cell(61558, 'N', '212'));
        Observer.Expect('cells', 'N.-=@~pqP0/0;;N.-z=@110,n1|120,n2~pqc110/0 c120/0 P0/120n2;;N.0=10,A@~ph10/0 qP10A/0;;N.02=10,A|20,B@210,n1|220,n2~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A|20,B|30,C@110,n1|120,n2|210,n1|310,n1|320,n2~ph10/0 h20/0 h30/0 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61559, 'N', '-') + Cell(61559, 'N', '-o') + Cell(61559, 'N', '-z') + Cell(61559, 'N', '0') + Cell(61559, 'N', '2') + Cell(61559, 'N', '00') + Cell(61559, 'N', '02') + Cell(61559, 'N', '20') + Cell(61559, 'N', '100') + Cell(61559, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61559, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61560, 'N', '-') + Cell(61560, 'N', '-o') + Cell(61560, 'N', '-z') + Cell(61560, 'N', '0') + Cell(61560, 'N', '2') + Cell(61560, 'N', '00') + Cell(61560, 'N', '02') + Cell(61560, 'N', '20') + Cell(61560, 'N', '100') + Cell(61560, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61560, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61561, 'N', '-') + Cell(61561, 'N', '-o') + Cell(61561, 'N', '-z') + Cell(61561, 'N', '0') + Cell(61561, 'N', '2') + Cell(61561, 'N', '00') + Cell(61561, 'N', '02') + Cell(61561, 'N', '20') + Cell(61561, 'N', '100') + Cell(61561, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61561, 'N', '212') + Cell(61561, 'HS1', '0') + Cell(61561, 'HS1', '1') + Cell(61561, 'HS1', '22') + Cell(61561, 'HS1', '302') + Cell(61561, 'HSA', '0') + Cell(61561, 'HSA', '1') + Cell(61561, 'HSA', '22') + Cell(61561, 'HSA', '302') + Cell(61561, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;HS1.0=~ph10/0 P10A/0;;HS1.1=~ph10/0 P10A/0;;HS1.22=~ph10/0 P20B/0;;HS1.302=~ph10/0 P20B/0;;HSA.0=~ph10/0 P10A/0;;HSA.1=~ph10/0 P10A/0;;HSA.22=~ph10/0 P20B/0;;HSA.302=~ph10/0 P20B/0;;HB1.0=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61561, 'HB1', '1') + Cell(61561, 'HB1', '22') + Cell(61561, 'HB1', '302') + Cell(61561, 'CS1', '0') + Cell(61561, 'CS1', '1') + Cell(61561, 'CS1', '22') + Cell(61561, 'CS1', '302') + Cell(61561, 'CSA', '0') + Cell(61561, 'CSA', '1') + Cell(61561, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=~ph10/0 P10A/0;;HB1.22=~ph10/0 P10A/0;;HB1.302=~ph10/0 P10A/0;;CS1.0=10,A,@~ph10/0 qP10A/0;;CS1.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A,120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;CS1.302=10,A,120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CSA.0=10,A,@~ph10/0 qP10A/0;;CSA.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A,@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61561, 'CSA', '302') + Cell(61561, 'CB1', '0') + Cell(61561, 'CB1', '1') + Cell(61561, 'CB1', '22') + Cell(61561, 'CB1', '302') + Cell(61561, 'HB2', '22') + Cell(61561, 'HB2', '33') + Cell(61561, 'HQ1', '22') + Cell(61561, 'HQ1', '33') + Cell(61561, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A,@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CB1.0=10,A,@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A~ph10/0 qc110/10 P20B/110n1;;CB1.302=10,A~ph10/0 qc110/10 P20B/110n1;;HB2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;HB2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61561, 'HQ2', '33') + Cell(61561, 'HP', '22') + Cell(61561, 'HP', '33') + Cell(61561, 'HD2', '22') + Cell(61561, 'HD2', '33') + Cell(61561, 'HM2', '22') + Cell(61561, 'HM2', '33') + Cell(61561, 'HI', '22') + Cell(61561, 'HI', '33') + Cell(61561, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20M/120n2;;HM2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20M/130n3;;HI.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P15I/120n2;;HI.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P15I/130n3;;HDC.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61561, 'HDC', '33') + Cell(61561, 'HNX', '22') + Cell(61561, 'HNX', '33') + Cell(61561, 'HFL', '22') + Cell(61561, 'HFL', '33') + Cell(61561, 'CB2', '22') + Cell(61561, 'CB2', '33') + Cell(61561, 'CQ1', '22') + Cell(61561, 'CQ1', '33') + Cell(61561, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HNX.22=20,B,210,n1|220,n2@~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B,210,n1|220,n2|230,n3@~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A,110,n1|~ph10/0 qc110/10 c120/10 P20B/120n2;;CB2.33=10,A,110,n1|~ph10/0 qc110/10 c120/10 P20B/120n2;;CQ1.22=10,A~ph10/0 qc110/10 ;;CQ1.33=10,A~ph10/0 qc110/10 ;;CQ2.22=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61561, 'CQ2', '33') + Cell(61561, 'CP', '22') + Cell(61561, 'CP', '33') + Cell(61561, 'CD2', '22') + Cell(61561, 'CD2', '33') + Cell(61561, 'CM2', '22') + Cell(61561, 'CM2', '33') + Cell(61561, 'CI', '22') + Cell(61561, 'CI', '33') + Cell(61561, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;CP.22=10,A~ph10/0 qP20B/0;;CP.33=10,A~ph10/0 qP20B/0;;CD2.22=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;CD2.33=10,A,110,n1|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CM2.22=10,A,110,n1|120,M@~ph10/0 qc110/10 c120/10 P20B/120M;;CM2.33=10,A,110,n1|120,M|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CI.22=10,A,110,n1|115,I|120,n2@~ph10/0 qc110/10 c115/10 c120/10 P20B/120n2;;CI.33=10,A,110,n1|115,I|120,n2|130,n3@~ph10/0 qc110/10 c115/10 c120/10 c130/10 P20B/130n3;;CDC.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61561, 'CDC', '33') + Cell(61561, 'CNX', '22') + Cell(61561, 'CNX', '33') + Cell(61561, 'CFL', '22') + Cell(61561, 'CFL', '33') + Cell(61561, 'CH2', '22') + Cell(61561, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CNX.22=10,A,120,n2@~ph10/0 qc110/10 P20B/120n2;;CNX.33=10,A,120,n2|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CFL.22=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;CFL.33=10,A,110,n1|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CH2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;CH2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61562, 'N', '-') + Cell(61562, 'N', '-o') + Cell(61562, 'N', '-z') + Cell(61562, 'N', '0') + Cell(61562, 'N', '2') + Cell(61562, 'N', '00') + Cell(61562, 'N', '02') + Cell(61562, 'N', '20') + Cell(61562, 'N', '100') + Cell(61562, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61562, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61563, 'N', '-') + Cell(61563, 'N', '-o') + Cell(61563, 'N', '-z') + Cell(61563, 'N', '0') + Cell(61563, 'N', '2') + Cell(61563, 'N', '00') + Cell(61563, 'N', '02') + Cell(61563, 'N', '20') + Cell(61563, 'N', '100') + Cell(61563, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61563, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61564, 'N', '-') + Cell(61564, 'N', '-o') + Cell(61564, 'N', '-z') + Cell(61564, 'N', '0') + Cell(61564, 'N', '2') + Cell(61564, 'N', '00') + Cell(61564, 'N', '02') + Cell(61564, 'N', '20') + Cell(61564, 'N', '100') + Cell(61564, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61564, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61565, 'N', '-') + Cell(61565, 'N', '-o') + Cell(61565, 'N', '-z') + Cell(61565, 'N', '0') + Cell(61565, 'N', '2') + Cell(61565, 'N', '00') + Cell(61565, 'N', '02') + Cell(61565, 'N', '20') + Cell(61565, 'N', '100') + Cell(61565, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61565, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61566, 'N', '-') + Cell(61566, 'N', '-o') + Cell(61566, 'N', '-z') + Cell(61566, 'N', '0') + Cell(61566, 'N', '2') + Cell(61566, 'N', '00') + Cell(61566, 'N', '02') + Cell(61566, 'N', '20') + Cell(61566, 'N', '100') + Cell(61566, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61566, 'N', '212') + Cell(61566, 'HS1', '0') + Cell(61566, 'HS1', '1') + Cell(61566, 'HS1', '22') + Cell(61566, 'HS1', '302') + Cell(61566, 'HSA', '0') + Cell(61566, 'HSA', '1') + Cell(61566, 'HSA', '22') + Cell(61566, 'HSA', '302') + Cell(61566, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;HS1.0=~ph10/0 P10A/0;;HS1.1=~ph10/0 P10A/0;;HS1.22=~ph10/0 P20B/0;;HS1.302=~ph10/0 P20B/0;;HSA.0=~ph10/0 P10A/0;;HSA.1=~ph10/0 P10A/0;;HSA.22=~ph10/0 P20B/0;;HSA.302=~ph10/0 P20B/0;;HB1.0=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61566, 'HB1', '1') + Cell(61566, 'HB1', '22') + Cell(61566, 'HB1', '302') + Cell(61566, 'CS1', '0') + Cell(61566, 'CS1', '1') + Cell(61566, 'CS1', '22') + Cell(61566, 'CS1', '302') + Cell(61566, 'CSA', '0') + Cell(61566, 'CSA', '1') + Cell(61566, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=~ph10/0 P10A/0;;HB1.22=~ph10/0 P10A/0;;HB1.302=~ph10/0 P10A/0;;CS1.0=10,A,@~ph10/0 qP10A/0;;CS1.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A,120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;CS1.302=10,A,120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CSA.0=10,A,@~ph10/0 qP10A/0;;CSA.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A,@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61566, 'CSA', '302') + Cell(61566, 'CB1', '0') + Cell(61566, 'CB1', '1') + Cell(61566, 'CB1', '22') + Cell(61566, 'CB1', '302') + Cell(61566, 'HB2', '22') + Cell(61566, 'HB2', '33') + Cell(61566, 'HQ1', '22') + Cell(61566, 'HQ1', '33') + Cell(61566, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A,@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CB1.0=10,A,@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A~ph10/0 qc110/10 P20B/110n1;;CB1.302=10,A~ph10/0 qc110/10 P20B/110n1;;HB2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;HB2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61566, 'HQ2', '33') + Cell(61566, 'HP', '22') + Cell(61566, 'HP', '33') + Cell(61566, 'HD2', '22') + Cell(61566, 'HD2', '33') + Cell(61566, 'HM2', '22') + Cell(61566, 'HM2', '33') + Cell(61566, 'HI', '22') + Cell(61566, 'HI', '33') + Cell(61566, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20M/120n2;;HM2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20M/130n3;;HI.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P15I/120n2;;HI.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P15I/130n3;;HDC.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61566, 'HDC', '33') + Cell(61566, 'HNX', '22') + Cell(61566, 'HNX', '33') + Cell(61566, 'HFL', '22') + Cell(61566, 'HFL', '33') + Cell(61566, 'CB2', '22') + Cell(61566, 'CB2', '33') + Cell(61566, 'CQ1', '22') + Cell(61566, 'CQ1', '33') + Cell(61566, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HNX.22=20,B,210,n1|220,n2@~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B,210,n1|220,n2|230,n3@~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A,110,n1|~ph10/0 qc110/10 c120/10 P20B/120n2;;CB2.33=10,A,110,n1|~ph10/0 qc110/10 c120/10 P20B/120n2;;CQ1.22=10,A~ph10/0 qc110/10 ;;CQ1.33=10,A~ph10/0 qc110/10 ;;CQ2.22=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61566, 'CQ2', '33') + Cell(61566, 'CP', '22') + Cell(61566, 'CP', '33') + Cell(61566, 'CD2', '22') + Cell(61566, 'CD2', '33') + Cell(61566, 'CM2', '22') + Cell(61566, 'CM2', '33') + Cell(61566, 'CI', '22') + Cell(61566, 'CI', '33') + Cell(61566, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;CP.22=10,A~ph10/0 qP20B/0;;CP.33=10,A~ph10/0 qP20B/0;;CD2.22=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;CD2.33=10,A,110,n1|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CM2.22=10,A,110,n1|120,M@~ph10/0 qc110/10 c120/10 P20B/120M;;CM2.33=10,A,110,n1|120,M|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CI.22=10,A,110,n1|115,I|120,n2@~ph10/0 qc110/10 c115/10 c120/10 P20B/120n2;;CI.33=10,A,110,n1|115,I|120,n2|130,n3@~ph10/0 qc110/10 c115/10 c120/10 c130/10 P20B/130n3;;CDC.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61566, 'CDC', '33') + Cell(61566, 'CNX', '22') + Cell(61566, 'CNX', '33') + Cell(61566, 'CFL', '22') + Cell(61566, 'CFL', '33') + Cell(61566, 'CH2', '22') + Cell(61566, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CNX.22=10,A,120,n2@~ph10/0 qc110/10 P20B/120n2;;CNX.33=10,A,120,n2|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CFL.22=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;CFL.33=10,A,110,n1|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CH2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;CH2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61567, 'N', '-') + Cell(61567, 'N', '-o') + Cell(61567, 'N', '-z') + Cell(61567, 'N', '0') + Cell(61567, 'N', '2') + Cell(61567, 'N', '00') + Cell(61567, 'N', '02') + Cell(61567, 'N', '20') + Cell(61567, 'N', '100') + Cell(61567, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1@~ph10/0 qh20/0 qc210/20 P20B/220n2;;N.20=10,A,110,n1@|20,B,@~ph10/0 qc110/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61567, 'N', '212') + Cell(61567, 'HS1', '0') + Cell(61567, 'HS1', '1') + Cell(61567, 'HS1', '22') + Cell(61567, 'HS1', '302') + Cell(61567, 'HSA', '0') + Cell(61567, 'HSA', '1') + Cell(61567, 'HSA', '22') + Cell(61567, 'HSA', '302') + Cell(61567, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@|20,B,210,n1@|30,C,310,n1@~ph10/0 qc110/10 h20/120 qc210/20 h30/210 qc310/30 P30C/320n2;;HS1.0=~ph10/0 P10A/0;;HS1.1=~ph10/0 P10A/0;;HS1.22=20,B,210,n1@~ph10/0 h20/0 qc210/20 P20B/220n2;;HS1.302=20,B,@|30,C,310,n1@~ph10/0 h20/0 qh30/0 qc310/30 P30C/320n2;;HSA.0=~ph10/0 P10A/0;;HSA.1=~ph10/0 P10A/0;;HSA.22=~ph10/0 h20/0 P20B/0;;HSA.302=~ph10/0 h20/0 h30/0 P30C/0;;HB1.0=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61567, 'HB1', '1') + Cell(61567, 'HB1', '22') + Cell(61567, 'HB1', '302') + Cell(61567, 'CS1', '0') + Cell(61567, 'CS1', '1') + Cell(61567, 'CS1', '22') + Cell(61567, 'CS1', '302') + Cell(61567, 'CSA', '0') + Cell(61567, 'CSA', '1') + Cell(61567, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=~ph10/0 P10A/0;;HB1.22=~ph10/0 P10A/0;;HB1.302=~ph10/0 P10A/0;;CS1.0=10,A,@~ph10/0 qP10A/0;;CS1.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A,@|20,B,@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CS1.302=10,A,@|20,B,@|30,C,@~ph10/0 qc110/10 h20/120 qh30/120 qc310/30 P30C/320n2;;CSA.0=10,A,@~ph10/0 qP10A/0;;CSA.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A,@|20,B,@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61567, 'CSA', '302') + Cell(61567, 'CB1', '0') + Cell(61567, 'CB1', '1') + Cell(61567, 'CB1', '22') + Cell(61567, 'CB1', '302') + Cell(61567, 'HB2', '22') + Cell(61567, 'HB2', '33') + Cell(61567, 'HQ1', '22') + Cell(61567, 'HQ1', '33') + Cell(61567, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A,@|20,B,@|30,C,@~ph10/0 qc110/10 h20/120 qh30/120 qc310/30 P30C/320n2;;CB1.0=10,A,@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CB1.302=10,A|20,B,@|30,C~ph10/0 qc110/10 h20/110 qh30/110 qc310/30 P30C/310n1;;HB2.22=10,A,110,n1@~ph10/0 qc110/10 h20/120 P20B/120n2;;HB2.33=10,A,110,n1@~ph10/0 qc110/10 h20/120 P20B/120n2;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A,110,n1@~ph10/0 qc110/10 h20/120 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61567, 'HQ2', '33') + Cell(61567, 'HP', '22') + Cell(61567, 'HP', '33') + Cell(61567, 'HD2', '22') + Cell(61567, 'HD2', '33') + Cell(61567, 'HM2', '22') + Cell(61567, 'HM2', '33') + Cell(61567, 'HI', '22') + Cell(61567, 'HI', '33') + Cell(61567, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A,110,n1@~ph10/0 qc110/10 h20/120 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HD2.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HM2.22=10,A,110,n1@|20,M,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20M/220n2;;HM2.33=10,A,110,n1@|20,M,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20M/220n2;;HI.22=10,A,110,n1@|15,I,@|20,B,210,n1@~ph10/0 qc110/10 h15/120 qh20/120 qc210/20 P20B/220n2;;HI.33=10,A,110,n1@|15,I,@|20,B,210,n1@~ph10/0 qc110/10 h15/120 qh20/120 qc210/20 P20B/220n2;;HDC.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61567, 'HDC', '33') + Cell(61567, 'HNX', '22') + Cell(61567, 'HNX', '33') + Cell(61567, 'HFL', '22') + Cell(61567, 'HFL', '33') + Cell(61567, 'CB2', '22') + Cell(61567, 'CB2', '33') + Cell(61567, 'CQ1', '22') + Cell(61567, 'CQ1', '33') + Cell(61567, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;HNX.22=20,B,210,n1@~ph10/0 qc210/20 P20B/220n2;;HNX.33=20,B,210,n1@~ph10/0 qc210/20 P20B/220n2;;HFL.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HFL.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;CB2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CB2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CQ1.22=10,A~ph10/0 qc110/10 ;;CQ1.33=10,A~ph10/0 qc110/10 ;;CQ2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61567, 'CQ2', '33') + Cell(61567, 'CP', '22') + Cell(61567, 'CP', '33') + Cell(61567, 'CD2', '22') + Cell(61567, 'CD2', '33') + Cell(61567, 'CM2', '22') + Cell(61567, 'CM2', '33') + Cell(61567, 'CI', '22') + Cell(61567, 'CI', '33') + Cell(61567, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CP.22=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CD2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CD2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CM2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220M;;CM2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220M;;CI.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/115 qc210/20 P20B/215I;;CI.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/115 qc210/20 P20B/215I;;CDC.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61567, 'CDC', '33') + Cell(61567, 'CNX', '22') + Cell(61567, 'CNX', '33') + Cell(61567, 'CFL', '22') + Cell(61567, 'CFL', '33') + Cell(61567, 'CH2', '22') + Cell(61567, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CNX.22=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CNX.33=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CFL.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CFL.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CH2.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;CH2.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61568, 'N', '-') + Cell(61568, 'N', '-o') + Cell(61568, 'N', '-z') + Cell(61568, 'N', '0') + Cell(61568, 'N', '2') + Cell(61568, 'N', '00') + Cell(61568, 'N', '02') + Cell(61568, 'N', '20') + Cell(61568, 'N', '100') + Cell(61568, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1@~ph10/0 qh20/0 qc210/20 P20B/220n2;;N.20=10,A,110,n1@|20,B,@~ph10/0 qc110/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61568, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@|20,B,210,n1@|30,C,310,n1@~ph10/0 qc110/10 h20/120 qc210/20 h30/210 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61569, 'N', '-') + Cell(61569, 'N', '-o') + Cell(61569, 'N', '-z') + Cell(61569, 'N', '0') + Cell(61569, 'N', '2') + Cell(61569, 'N', '00') + Cell(61569, 'N', '02') + Cell(61569, 'N', '20') + Cell(61569, 'N', '100') + Cell(61569, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A,110,n1|120,n2@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61569, 'N', '212') + Cell(61569, 'HS1', '0') + Cell(61569, 'HS1', '1') + Cell(61569, 'HS1', '22') + Cell(61569, 'HS1', '302') + Cell(61569, 'HSA', '0') + Cell(61569, 'HSA', '1') + Cell(61569, 'HSA', '22') + Cell(61569, 'HSA', '302') + Cell(61569, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;HS1.0=~ph10/0 P10A/0;;HS1.1=~ph10/0 P10A/0;;HS1.22=20,B,210,n1|220,n2@~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HS1.302=20,B,@|30,C,310,n1|320,n2@~ph10/0 h20/0 qh30/0 qc310/30 c320/30 P30C/320n2;;HSA.0=~ph10/0 P10A/0;;HSA.1=~ph10/0 P10A/0;;HSA.22=~ph10/0 h20/0 P20B/0;;HSA.302=~ph10/0 h20/0 h30/0 P30C/0;;HB1.0=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61569, 'HB1', '1') + Cell(61569, 'HB1', '22') + Cell(61569, 'HB1', '302') + Cell(61569, 'CS1', '0') + Cell(61569, 'CS1', '1') + Cell(61569, 'CS1', '22') + Cell(61569, 'CS1', '302') + Cell(61569, 'CSA', '0') + Cell(61569, 'CSA', '1') + Cell(61569, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=~ph10/0 P10A/0;;HB1.22=~ph10/0 P10A/0;;HB1.302=~ph10/0 P10A/0;;CS1.0=10,A,@~ph10/0 qP10A/0;;CS1.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;CS1.302=10,A,120,n2|130,n3@|20,B,@|30,C,320,n2@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qh30/130 qc310/30 c320/30 P30C/320n2;;CSA.0=10,A,@~ph10/0 qP10A/0;;CSA.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A,@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61569, 'CSA', '302') + Cell(61569, 'CB1', '0') + Cell(61569, 'CB1', '1') + Cell(61569, 'CB1', '22') + Cell(61569, 'CB1', '302') + Cell(61569, 'HB2', '22') + Cell(61569, 'HB2', '33') + Cell(61569, 'HQ1', '22') + Cell(61569, 'HQ1', '33') + Cell(61569, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A,@|20,B,@|30,C,@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qh30/130 qc310/30 c320/30 P30C/320n2;;CB1.0=10,A,@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CB1.302=10,A|20,B,@|30,C~ph10/0 qc110/10 h20/110 qh30/110 qc310/30 P30C/310n1;;HB2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 h20/120 P20B/120n2;;HB2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 P20B/130n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 h20/120 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61569, 'HQ2', '33') + Cell(61569, 'HP', '22') + Cell(61569, 'HP', '33') + Cell(61569, 'HD2', '22') + Cell(61569, 'HD2', '33') + Cell(61569, 'HM2', '22') + Cell(61569, 'HM2', '33') + Cell(61569, 'HI', '22') + Cell(61569, 'HI', '33') + Cell(61569, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A,110,n1|120,n2@|20,M,210,n1|220,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20M/220n2;;HM2.33=10,A,110,n1|120,n2|130,n3@|20,M,210,n1|220,n2|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10,A,110,n1|120,n2@|15,I,@|20,B,210,n1|220,n2@~ph10/0 qc110/10 c120/10 h15/120 qh20/120 qc210/20 c220/20 P20B/220n2;;HI.33=10,A,110,n1|120,n2|130,n3@|15,I,@|20,B,210,n1|220,n2|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h15/130 qh20/130 qc210/20 c220/20 c230/20 P20B/230n3;;HDC.22=10,A,110,n1|120,n2@|20,B,210,n1|220,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61569, 'HDC', '33') + Cell(61569, 'HNX', '22') + Cell(61569, 'HNX', '33') + Cell(61569, 'HFL', '22') + Cell(61569, 'HFL', '33') + Cell(61569, 'CB2', '22') + Cell(61569, 'CB2', '33') + Cell(61569, 'CQ1', '22') + Cell(61569, 'CQ1', '33') + Cell(61569, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A,110,n1|120,n2|130,n3@|20,B,210,n1|220,n2|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20,B,210,n1|220,n2@~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B,210,n1|220,n2|230,n3@~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A,110,n1||20,B,210,n1|~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;CB2.33=10,A,110,n1||20,B,210,n1|~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;CQ1.22=10,A~ph10/0 qc110/10 ;;CQ1.33=10,A~ph10/0 qc110/10 ;;CQ2.22=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61569, 'CQ2', '33') + Cell(61569, 'CP', '22') + Cell(61569, 'CP', '33') + Cell(61569, 'CD2', '22') + Cell(61569, 'CD2', '33') + Cell(61569, 'CM2', '22') + Cell(61569, 'CM2', '33') + Cell(61569, 'CI', '22') + Cell(61569, 'CI', '33') + Cell(61569, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;CP.22=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CD2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CD2.33=10,A,110,n1|130,n3@|20,B,210,n1|230,n3@~ph10/0 qc110/10 c130/10 h20/130 qc210/20 c230/20 P20B/230n3;;CM2.22=10,A,110,n1|120,M@|20,B,210,n1|220,M@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220M;;CM2.33=10,A,110,n1|120,M|130,n3@|20,B,210,n1|220,M|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10,A,110,n1|115,I|120,n2@|20,B,210,n1|215,I|220,n2@~ph10/0 qc110/10 c115/10 c120/10 h20/120 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10,A,110,n1|115,I|120,n2|130,n3@|20,B,210,n1|215,I|220,n2|230,n3@~ph10/0 qc110/10 c115/10 c120/10 c130/10 h20/130 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10,A,110,n1|120,n2@|20,B,210,n1|220,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61569, 'CDC', '33') + Cell(61569, 'CNX', '22') + Cell(61569, 'CNX', '33') + Cell(61569, 'CFL', '22') + Cell(61569, 'CFL', '33') + Cell(61569, 'CH2', '22') + Cell(61569, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A,110,n1|120,n2|130,n3@|20,B,210,n1|220,n2|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CNX.33=10,A,120,n2|130,n3@|20,B,220,n2|230,n3@~ph10/0 qc110/10 c130/10 h20/130 qc210/20 c230/20 P20B/230n3;;CFL.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CFL.33=10,A,110,n1|130,n3@|20,B,210,n1|230,n3@~ph10/0 qc110/10 c130/10 h20/130 qc210/20 c230/20 P20B/230n3;;CH2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;CH2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61570, 'N', '-') + Cell(61570, 'N', '-o') + Cell(61570, 'N', '-z') + Cell(61570, 'N', '0') + Cell(61570, 'N', '2') + Cell(61570, 'N', '00') + Cell(61570, 'N', '02') + Cell(61570, 'N', '20') + Cell(61570, 'N', '100') + Cell(61570, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A,110,n1|120,n2@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61570, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61571, 'N', '-') + Cell(61571, 'N', '-o') + Cell(61571, 'N', '-z') + Cell(61571, 'N', '0') + Cell(61571, 'N', '2') + Cell(61571, 'N', '00') + Cell(61571, 'N', '02') + Cell(61571, 'N', '20') + Cell(61571, 'N', '100') + Cell(61571, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1@~ph10/0 qh20/0 qc210/20 P20B/220n2;;N.20=10,A,110,n1@|20,B,@~ph10/0 qc110/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61571, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@|20,B,210,n1@|30,C,310,n1@~ph10/0 qc110/10 h20/120 qc210/20 h30/210 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61572, 'N', '-') + Cell(61572, 'N', '-o') + Cell(61572, 'N', '-z') + Cell(61572, 'N', '0') + Cell(61572, 'N', '2') + Cell(61572, 'N', '00') + Cell(61572, 'N', '02') + Cell(61572, 'N', '20') + Cell(61572, 'N', '100') + Cell(61572, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1@~ph10/0 qh20/0 qc210/20 P20B/220n2;;N.20=10,A,110,n1@|20,B,@~ph10/0 qc110/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61572, 'N', '212') + Cell(61572, 'HS1', '0') + Cell(61572, 'HS1', '1') + Cell(61572, 'HS1', '22') + Cell(61572, 'HS1', '302') + Cell(61572, 'HSA', '0') + Cell(61572, 'HSA', '1') + Cell(61572, 'HSA', '22') + Cell(61572, 'HSA', '302') + Cell(61572, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@|20,B,210,n1@|30,C,310,n1@~ph10/0 qc110/10 h20/120 qc210/20 h30/210 qc310/30 P30C/320n2;;HS1.0=~ph10/0 P10A/0;;HS1.1=~ph10/0 P10A/0;;HS1.22=20,B,210,n1@~ph10/0 h20/0 qc210/20 P20B/220n2;;HS1.302=20,B,@|30,C,310,n1@~ph10/0 h20/0 qh30/0 qc310/30 P30C/320n2;;HSA.0=~ph10/0 P10A/0;;HSA.1=~ph10/0 P10A/0;;HSA.22=~ph10/0 h20/0 P20B/0;;HSA.302=~ph10/0 h20/0 h30/0 P30C/0;;HB1.0=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61572, 'HB1', '1') + Cell(61572, 'HB1', '22') + Cell(61572, 'HB1', '302') + Cell(61572, 'CS1', '0') + Cell(61572, 'CS1', '1') + Cell(61572, 'CS1', '22') + Cell(61572, 'CS1', '302') + Cell(61572, 'CSA', '0') + Cell(61572, 'CSA', '1') + Cell(61572, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=~ph10/0 P10A/0;;HB1.22=~ph10/0 P10A/0;;HB1.302=~ph10/0 P10A/0;;CS1.0=10,A,@~ph10/0 qP10A/0;;CS1.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A,@|20,B,@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CS1.302=10,A,@|20,B,@|30,C,@~ph10/0 qc110/10 h20/120 qh30/120 qc310/30 P30C/320n2;;CSA.0=10,A,@~ph10/0 qP10A/0;;CSA.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A,@|20,B,@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61572, 'CSA', '302') + Cell(61572, 'CB1', '0') + Cell(61572, 'CB1', '1') + Cell(61572, 'CB1', '22') + Cell(61572, 'CB1', '302') + Cell(61572, 'HB2', '22') + Cell(61572, 'HB2', '33') + Cell(61572, 'HQ1', '22') + Cell(61572, 'HQ1', '33') + Cell(61572, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A,@|20,B,@|30,C,@~ph10/0 qc110/10 h20/120 qh30/120 qc310/30 P30C/320n2;;CB1.0=10,A,@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CB1.302=10,A|20,B,@|30,C~ph10/0 qc110/10 h20/110 qh30/110 qc310/30 P30C/310n1;;HB2.22=10,A,110,n1@~ph10/0 qc110/10 h20/120 P20B/120n2;;HB2.33=10,A,110,n1@~ph10/0 qc110/10 h20/120 P20B/120n2;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A,110,n1@~ph10/0 qc110/10 h20/120 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61572, 'HQ2', '33') + Cell(61572, 'HP', '22') + Cell(61572, 'HP', '33') + Cell(61572, 'HD2', '22') + Cell(61572, 'HD2', '33') + Cell(61572, 'HM2', '22') + Cell(61572, 'HM2', '33') + Cell(61572, 'HI', '22') + Cell(61572, 'HI', '33') + Cell(61572, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A,110,n1@~ph10/0 qc110/10 h20/120 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HD2.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HM2.22=10,A,110,n1@|20,M,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20M/220n2;;HM2.33=10,A,110,n1@|20,M,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20M/220n2;;HI.22=10,A,110,n1@|15,I,@|20,B,210,n1@~ph10/0 qc110/10 h15/120 qh20/120 qc210/20 P20B/220n2;;HI.33=10,A,110,n1@|15,I,@|20,B,210,n1@~ph10/0 qc110/10 h15/120 qh20/120 qc210/20 P20B/220n2;;HDC.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61572, 'HDC', '33') + Cell(61572, 'HNX', '22') + Cell(61572, 'HNX', '33') + Cell(61572, 'HFL', '22') + Cell(61572, 'HFL', '33') + Cell(61572, 'CB2', '22') + Cell(61572, 'CB2', '33') + Cell(61572, 'CQ1', '22') + Cell(61572, 'CQ1', '33') + Cell(61572, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;HNX.22=20,B,210,n1@~ph10/0 qc210/20 P20B/220n2;;HNX.33=20,B,210,n1@~ph10/0 qc210/20 P20B/220n2;;HFL.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HFL.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;CB2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CB2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CQ1.22=10,A~ph10/0 qc110/10 ;;CQ1.33=10,A~ph10/0 qc110/10 ;;CQ2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61572, 'CQ2', '33') + Cell(61572, 'CP', '22') + Cell(61572, 'CP', '33') + Cell(61572, 'CD2', '22') + Cell(61572, 'CD2', '33') + Cell(61572, 'CM2', '22') + Cell(61572, 'CM2', '33') + Cell(61572, 'CI', '22') + Cell(61572, 'CI', '33') + Cell(61572, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CP.22=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CD2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CD2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CM2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220M;;CM2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220M;;CI.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/115 qc210/20 P20B/215I;;CI.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/115 qc210/20 P20B/215I;;CDC.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61572, 'CDC', '33') + Cell(61572, 'CNX', '22') + Cell(61572, 'CNX', '33') + Cell(61572, 'CFL', '22') + Cell(61572, 'CFL', '33') + Cell(61572, 'CH2', '22') + Cell(61572, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CNX.22=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CNX.33=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CFL.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CFL.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CH2.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;CH2.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61573, 'N', '-') + Cell(61573, 'N', '-o') + Cell(61573, 'N', '-z') + Cell(61573, 'N', '0') + Cell(61573, 'N', '2') + Cell(61573, 'N', '00') + Cell(61573, 'N', '02') + Cell(61573, 'N', '20') + Cell(61573, 'N', '100') + Cell(61573, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A,110,n1|120,n2@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61573, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61574, 'N', '-') + Cell(61574, 'N', '-o') + Cell(61574, 'N', '-z') + Cell(61574, 'N', '0') + Cell(61574, 'N', '2') + Cell(61574, 'N', '00') + Cell(61574, 'N', '02') + Cell(61574, 'N', '20') + Cell(61574, 'N', '100') + Cell(61574, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A,110,n1|120,n2@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61574, 'N', '212') + Cell(61574, 'HS1', '0') + Cell(61574, 'HS1', '1') + Cell(61574, 'HS1', '22') + Cell(61574, 'HS1', '302') + Cell(61574, 'HSA', '0') + Cell(61574, 'HSA', '1') + Cell(61574, 'HSA', '22') + Cell(61574, 'HSA', '302') + Cell(61574, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;HS1.0=~ph10/0 P10A/0;;HS1.1=~ph10/0 P10A/0;;HS1.22=20,B,210,n1|220,n2@~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HS1.302=20,B,@|30,C,310,n1|320,n2@~ph10/0 h20/0 qh30/0 qc310/30 c320/30 P30C/320n2;;HSA.0=~ph10/0 P10A/0;;HSA.1=~ph10/0 P10A/0;;HSA.22=~ph10/0 h20/0 P20B/0;;HSA.302=~ph10/0 h20/0 h30/0 P30C/0;;HB1.0=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61574, 'HB1', '1') + Cell(61574, 'HB1', '22') + Cell(61574, 'HB1', '302') + Cell(61574, 'CS1', '0') + Cell(61574, 'CS1', '1') + Cell(61574, 'CS1', '22') + Cell(61574, 'CS1', '302') + Cell(61574, 'CSA', '0') + Cell(61574, 'CSA', '1') + Cell(61574, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=~ph10/0 P10A/0;;HB1.22=~ph10/0 P10A/0;;HB1.302=~ph10/0 P10A/0;;CS1.0=10,A,@~ph10/0 qP10A/0;;CS1.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;CS1.302=10,A,120,n2|130,n3@|20,B,@|30,C,320,n2@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qh30/130 qc310/30 c320/30 P30C/320n2;;CSA.0=10,A,@~ph10/0 qP10A/0;;CSA.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A,@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61574, 'CSA', '302') + Cell(61574, 'CB1', '0') + Cell(61574, 'CB1', '1') + Cell(61574, 'CB1', '22') + Cell(61574, 'CB1', '302') + Cell(61574, 'HB2', '22') + Cell(61574, 'HB2', '33') + Cell(61574, 'HQ1', '22') + Cell(61574, 'HQ1', '33') + Cell(61574, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A,@|20,B,@|30,C,@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qh30/130 qc310/30 c320/30 P30C/320n2;;CB1.0=10,A,@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CB1.302=10,A|20,B,@|30,C~ph10/0 qc110/10 h20/110 qh30/110 qc310/30 P30C/310n1;;HB2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 h20/120 P20B/120n2;;HB2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 P20B/130n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 h20/120 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61574, 'HQ2', '33') + Cell(61574, 'HP', '22') + Cell(61574, 'HP', '33') + Cell(61574, 'HD2', '22') + Cell(61574, 'HD2', '33') + Cell(61574, 'HM2', '22') + Cell(61574, 'HM2', '33') + Cell(61574, 'HI', '22') + Cell(61574, 'HI', '33') + Cell(61574, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A,110,n1|120,n2@|20,M,210,n1|220,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20M/220n2;;HM2.33=10,A,110,n1|120,n2|130,n3@|20,M,210,n1|220,n2|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qc210/20 c220/20 c230/20 P20M/230n3;;HI.22=10,A,110,n1|120,n2@|15,I,@|20,B,210,n1|220,n2@~ph10/0 qc110/10 c120/10 h15/120 qh20/120 qc210/20 c220/20 P20B/220n2;;HI.33=10,A,110,n1|120,n2|130,n3@|15,I,@|20,B,210,n1|220,n2|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h15/130 qh20/130 qc210/20 c220/20 c230/20 P20B/230n3;;HDC.22=10,A,110,n1|120,n2@|20,B,210,n1|220,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61574, 'HDC', '33') + Cell(61574, 'HNX', '22') + Cell(61574, 'HNX', '33') + Cell(61574, 'HFL', '22') + Cell(61574, 'HFL', '33') + Cell(61574, 'CB2', '22') + Cell(61574, 'CB2', '33') + Cell(61574, 'CQ1', '22') + Cell(61574, 'CQ1', '33') + Cell(61574, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A,110,n1|120,n2|130,n3@|20,B,210,n1|220,n2|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qc210/20 c220/20 c230/20 P20B/230n3;;HNX.22=20,B,210,n1|220,n2@~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B,210,n1|220,n2|230,n3@~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A,110,n1||20,B,210,n1|~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;CB2.33=10,A,110,n1||20,B,210,n1|~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;CQ1.22=10,A~ph10/0 qc110/10 ;;CQ1.33=10,A~ph10/0 qc110/10 ;;CQ2.22=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61574, 'CQ2', '33') + Cell(61574, 'CP', '22') + Cell(61574, 'CP', '33') + Cell(61574, 'CD2', '22') + Cell(61574, 'CD2', '33') + Cell(61574, 'CM2', '22') + Cell(61574, 'CM2', '33') + Cell(61574, 'CI', '22') + Cell(61574, 'CI', '33') + Cell(61574, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;CP.22=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CD2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CD2.33=10,A,110,n1|130,n3@|20,B,210,n1|230,n3@~ph10/0 qc110/10 c130/10 h20/130 qc210/20 c230/20 P20B/230n3;;CM2.22=10,A,110,n1|120,M@|20,B,210,n1|220,M@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220M;;CM2.33=10,A,110,n1|120,M|130,n3@|20,B,210,n1|220,M|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qc210/20 c220/20 c230/20 P20B/230n3;;CI.22=10,A,110,n1|115,I|120,n2@|20,B,210,n1|215,I|220,n2@~ph10/0 qc110/10 c115/10 c120/10 h20/120 qc210/20 c215/20 c220/20 P20B/220n2;;CI.33=10,A,110,n1|115,I|120,n2|130,n3@|20,B,210,n1|215,I|220,n2|230,n3@~ph10/0 qc110/10 c115/10 c120/10 c130/10 h20/130 qc210/20 c215/20 c220/20 c230/20 P20B/230n3;;CDC.22=10,A,110,n1|120,n2@|20,B,210,n1|220,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61574, 'CDC', '33') + Cell(61574, 'CNX', '22') + Cell(61574, 'CNX', '33') + Cell(61574, 'CFL', '22') + Cell(61574, 'CFL', '33') + Cell(61574, 'CH2', '22') + Cell(61574, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A,110,n1|120,n2|130,n3@|20,B,210,n1|220,n2|230,n3@~ph10/0 qc110/10 c120/10 c130/10 h20/130 qc210/20 c220/20 c230/20 P20B/230n3;;CNX.22=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CNX.33=10,A,120,n2|130,n3@|20,B,220,n2|230,n3@~ph10/0 qc110/10 c130/10 h20/130 qc210/20 c230/20 P20B/230n3;;CFL.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CFL.33=10,A,110,n1|130,n3@|20,B,210,n1|230,n3@~ph10/0 qc110/10 c130/10 h20/130 qc210/20 c230/20 P20B/230n3;;CH2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;CH2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61575, 'N', '-') + Cell(61575, 'N', '-o') + Cell(61575, 'N', '-z') + Cell(61575, 'N', '0') + Cell(61575, 'N', '2') + Cell(61575, 'N', '00') + Cell(61575, 'N', '02') + Cell(61575, 'N', '20') + Cell(61575, 'N', '100') + Cell(61575, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61575, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61576, 'N', '-') + Cell(61576, 'N', '-o') + Cell(61576, 'N', '-z') + Cell(61576, 'N', '0') + Cell(61576, 'N', '2') + Cell(61576, 'N', '00') + Cell(61576, 'N', '02') + Cell(61576, 'N', '20') + Cell(61576, 'N', '100') + Cell(61576, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61576, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61577, 'N', '-') + Cell(61577, 'N', '-o') + Cell(61577, 'N', '-z') + Cell(61577, 'N', '0') + Cell(61577, 'N', '2') + Cell(61577, 'N', '00') + Cell(61577, 'N', '02') + Cell(61577, 'N', '20') + Cell(61577, 'N', '100') + Cell(61577, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61577, 'N', '212') + Cell(61577, 'HS1', '0') + Cell(61577, 'HS1', '1') + Cell(61577, 'HS1', '22') + Cell(61577, 'HS1', '302') + Cell(61577, 'HSA', '0') + Cell(61577, 'HSA', '1') + Cell(61577, 'HSA', '22') + Cell(61577, 'HSA', '302') + Cell(61577, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;HS1.0=~ph10/0 P10A/0;;HS1.1=~ph10/0 P10A/0;;HS1.22=~ph10/0 P20B/0;;HS1.302=~ph10/0 P20B/0;;HSA.0=~ph10/0 P10A/0;;HSA.1=~ph10/0 P10A/0;;HSA.22=~ph10/0 P20B/0;;HSA.302=~ph10/0 P20B/0;;HB1.0=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61577, 'HB1', '1') + Cell(61577, 'HB1', '22') + Cell(61577, 'HB1', '302') + Cell(61577, 'CS1', '0') + Cell(61577, 'CS1', '1') + Cell(61577, 'CS1', '22') + Cell(61577, 'CS1', '302') + Cell(61577, 'CSA', '0') + Cell(61577, 'CSA', '1') + Cell(61577, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=~ph10/0 P10A/0;;HB1.22=~ph10/0 P10A/0;;HB1.302=~ph10/0 P10A/0;;CS1.0=10,A,@~ph10/0 qP10A/0;;CS1.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A,120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;CS1.302=10,A,120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CSA.0=10,A,@~ph10/0 qP10A/0;;CSA.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A,@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61577, 'CSA', '302') + Cell(61577, 'CB1', '0') + Cell(61577, 'CB1', '1') + Cell(61577, 'CB1', '22') + Cell(61577, 'CB1', '302') + Cell(61577, 'HB2', '22') + Cell(61577, 'HB2', '33') + Cell(61577, 'HQ1', '22') + Cell(61577, 'HQ1', '33') + Cell(61577, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A,@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CB1.0=10,A,@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A~ph10/0 qc110/10 P20B/110n1;;CB1.302=10,A~ph10/0 qc110/10 P20B/110n1;;HB2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;HB2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61577, 'HQ2', '33') + Cell(61577, 'HP', '22') + Cell(61577, 'HP', '33') + Cell(61577, 'HD2', '22') + Cell(61577, 'HD2', '33') + Cell(61577, 'HM2', '22') + Cell(61577, 'HM2', '33') + Cell(61577, 'HI', '22') + Cell(61577, 'HI', '33') + Cell(61577, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HD2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;HM2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20M/120n2;;HM2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20M/130n3;;HI.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P15I/120n2;;HI.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P15I/130n3;;HDC.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61577, 'HDC', '33') + Cell(61577, 'HNX', '22') + Cell(61577, 'HNX', '33') + Cell(61577, 'HFL', '22') + Cell(61577, 'HFL', '33') + Cell(61577, 'CB2', '22') + Cell(61577, 'CB2', '33') + Cell(61577, 'CQ1', '22') + Cell(61577, 'CQ1', '33') + Cell(61577, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;HNX.22=20,B,210,n1|220,n2@~ph10/0 qc210/20 c220/20 P20B/220n2;;HNX.33=20,B,210,n1|220,n2|230,n3@~ph10/0 qc210/20 c220/20 c230/20 P20B/230n3;;HFL.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;HFL.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;CB2.22=10,A,110,n1|~ph10/0 qc110/10 c120/10 P20B/120n2;;CB2.33=10,A,110,n1|~ph10/0 qc110/10 c120/10 P20B/120n2;;CQ1.22=10,A~ph10/0 qc110/10 ;;CQ1.33=10,A~ph10/0 qc110/10 ;;CQ2.22=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61577, 'CQ2', '33') + Cell(61577, 'CP', '22') + Cell(61577, 'CP', '33') + Cell(61577, 'CD2', '22') + Cell(61577, 'CD2', '33') + Cell(61577, 'CM2', '22') + Cell(61577, 'CM2', '33') + Cell(61577, 'CI', '22') + Cell(61577, 'CI', '33') + Cell(61577, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A,110,n1~ph10/0 qc110/10 c120/10 ;;CP.22=10,A~ph10/0 qP20B/0;;CP.33=10,A~ph10/0 qP20B/0;;CD2.22=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;CD2.33=10,A,110,n1|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CM2.22=10,A,110,n1|120,M@~ph10/0 qc110/10 c120/10 P20B/120M;;CM2.33=10,A,110,n1|120,M|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CI.22=10,A,110,n1|115,I|120,n2@~ph10/0 qc110/10 c115/10 c120/10 P20B/120n2;;CI.33=10,A,110,n1|115,I|120,n2|130,n3@~ph10/0 qc110/10 c115/10 c120/10 c130/10 P20B/130n3;;CDC.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61577, 'CDC', '33') + Cell(61577, 'CNX', '22') + Cell(61577, 'CNX', '33') + Cell(61577, 'CFL', '22') + Cell(61577, 'CFL', '33') + Cell(61577, 'CH2', '22') + Cell(61577, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P20B/130n3;;CNX.22=10,A,120,n2@~ph10/0 qc110/10 P20B/120n2;;CNX.33=10,A,120,n2|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CFL.22=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;CFL.33=10,A,110,n1|130,n3@~ph10/0 qc110/10 c130/10 P20B/130n3;;CH2.22=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;CH2.33=10,A,110,n1|120,n2|130,n3@~ph10/0 qc110/10 c120/10 c130/10 P10A/130n3;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61578, 'N', '-') + Cell(61578, 'N', '-o') + Cell(61578, 'N', '-z') + Cell(61578, 'N', '0') + Cell(61578, 'N', '2') + Cell(61578, 'N', '00') + Cell(61578, 'N', '02') + Cell(61578, 'N', '20') + Cell(61578, 'N', '100') + Cell(61578, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61578, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61579, 'N', '-') + Cell(61579, 'N', '-o') + Cell(61579, 'N', '-z') + Cell(61579, 'N', '0') + Cell(61579, 'N', '2') + Cell(61579, 'N', '00') + Cell(61579, 'N', '02') + Cell(61579, 'N', '20') + Cell(61579, 'N', '100') + Cell(61579, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinOnce_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61579, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61580, 'N', '-') + Cell(61580, 'N', '-o') + Cell(61580, 'N', '-z') + Cell(61580, 'N', '0') + Cell(61580, 'N', '2') + Cell(61580, 'N', '00') + Cell(61580, 'N', '02') + Cell(61580, 'N', '20') + Cell(61580, 'N', '100') + Cell(61580, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinOnce_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61580, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61581, 'N', '-') + Cell(61581, 'N', '-o') + Cell(61581, 'N', '-z') + Cell(61581, 'N', '0') + Cell(61581, 'N', '2') + Cell(61581, 'N', '00') + Cell(61581, 'N', '02') + Cell(61581, 'N', '20') + Cell(61581, 'N', '100') + Cell(61581, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61581, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61582, 'N', '-') + Cell(61582, 'N', '-o') + Cell(61582, 'N', '-z') + Cell(61582, 'N', '0') + Cell(61582, 'N', '2') + Cell(61582, 'N', '00') + Cell(61582, 'N', '02') + Cell(61582, 'N', '20') + Cell(61582, 'N', '100') + Cell(61582, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@~ph10/0 qP20B/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.20=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;N.100=10,A,110,n1@~ph10/0 qc110/10 P20B/110n1;;N.001=10,A,@~ph10/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61582, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61583, 'N', '-') + Cell(61583, 'N', '-o') + Cell(61583, 'N', '-z') + Cell(61583, 'N', '0') + Cell(61583, 'N', '2') + Cell(61583, 'N', '00') + Cell(61583, 'N', '02') + Cell(61583, 'N', '20') + Cell(61583, 'N', '100') + Cell(61583, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1@~ph10/0 qh20/0 qc210/20 P20B/220n2;;N.20=10,A,110,n1@|20,B,@~ph10/0 qc110/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61583, 'N', '212') + Cell(61583, 'HS1', '0') + Cell(61583, 'HS1', '1') + Cell(61583, 'HS1', '22') + Cell(61583, 'HS1', '302') + Cell(61583, 'HSA', '0') + Cell(61583, 'HSA', '1') + Cell(61583, 'HSA', '22') + Cell(61583, 'HSA', '302') + Cell(61583, 'HB1', '0'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@|20,B,210,n1@|30,C,310,n1@~ph10/0 qc110/10 h20/120 qc210/20 h30/210 qc310/30 P30C/320n2;;HS1.0=~ph10/0 P10A/0;;HS1.1=~ph10/0 P10A/0;;HS1.22=20,B,210,n1@~ph10/0 h20/0 qc210/20 P20B/220n2;;HS1.302=20,B,@|30,C,310,n1@~ph10/0 h20/0 qh30/0 qc310/30 P30C/320n2;;HSA.0=~ph10/0 P10A/0;;HSA.1=~ph10/0 P10A/0;;HSA.22=~ph10/0 h20/0 P20B/0;;HSA.302=~ph10/0 h20/0 h30/0 P30C/0;;HB1.0=~ph10/0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61583, 'HB1', '1') + Cell(61583, 'HB1', '22') + Cell(61583, 'HB1', '302') + Cell(61583, 'CS1', '0') + Cell(61583, 'CS1', '1') + Cell(61583, 'CS1', '22') + Cell(61583, 'CS1', '302') + Cell(61583, 'CSA', '0') + Cell(61583, 'CSA', '1') + Cell(61583, 'CSA', '22'));
        Observer.Expect('cells', 'HB1.1=~ph10/0 P10A/0;;HB1.22=~ph10/0 P10A/0;;HB1.302=~ph10/0 P10A/0;;CS1.0=10,A,@~ph10/0 qP10A/0;;CS1.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CS1.22=10,A,@|20,B,@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CS1.302=10,A,@|20,B,@|30,C,@~ph10/0 qc110/10 h20/120 qh30/120 qc310/30 P30C/320n2;;CSA.0=10,A,@~ph10/0 qP10A/0;;CSA.1=10,A,@~ph10/0 qc110/10 P10A/110n1;;CSA.22=10,A,@|20,B,@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61583, 'CSA', '302') + Cell(61583, 'CB1', '0') + Cell(61583, 'CB1', '1') + Cell(61583, 'CB1', '22') + Cell(61583, 'CB1', '302') + Cell(61583, 'HB2', '22') + Cell(61583, 'HB2', '33') + Cell(61583, 'HQ1', '22') + Cell(61583, 'HQ1', '33') + Cell(61583, 'HQ2', '22'));
        Observer.Expect('cells', 'CSA.302=10,A,@|20,B,@|30,C,@~ph10/0 qc110/10 h20/120 qh30/120 qc310/30 P30C/320n2;;CB1.0=10,A,@~ph10/0 qP10A/0;;CB1.1=10,A~ph10/0 qc110/10 P10A/110n1;;CB1.22=10,A|20,B~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CB1.302=10,A|20,B,@|30,C~ph10/0 qc110/10 h20/110 qh30/110 qc310/30 P30C/310n1;;HB2.22=10,A,110,n1@~ph10/0 qc110/10 h20/120 P20B/120n2;;HB2.33=10,A,110,n1@~ph10/0 qc110/10 h20/120 P20B/120n2;;HQ1.22=~ph10/0 ;;HQ1.33=~ph10/0 ;;HQ2.22=10,A,110,n1@~ph10/0 qc110/10 h20/120 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61583, 'HQ2', '33') + Cell(61583, 'HP', '22') + Cell(61583, 'HP', '33') + Cell(61583, 'HD2', '22') + Cell(61583, 'HD2', '33') + Cell(61583, 'HM2', '22') + Cell(61583, 'HM2', '33') + Cell(61583, 'HI', '22') + Cell(61583, 'HI', '33') + Cell(61583, 'HDC', '22'));
        Observer.Expect('cells', 'HQ2.33=10,A,110,n1@~ph10/0 qc110/10 h20/120 ;;HP.22=~pP0/0;;HP.33=~pP0/0;;HD2.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HD2.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HM2.22=10,A,110,n1@|20,M,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20M/220n2;;HM2.33=10,A,110,n1@|20,M,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20M/220n2;;HI.22=10,A,110,n1@|15,I,@|20,B,210,n1@~ph10/0 qc110/10 h15/120 qh20/120 qc210/20 P20B/220n2;;HI.33=10,A,110,n1@|15,I,@|20,B,210,n1@~ph10/0 qc110/10 h15/120 qh20/120 qc210/20 P20B/220n2;;HDC.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61583, 'HDC', '33') + Cell(61583, 'HNX', '22') + Cell(61583, 'HNX', '33') + Cell(61583, 'HFL', '22') + Cell(61583, 'HFL', '33') + Cell(61583, 'CB2', '22') + Cell(61583, 'CB2', '33') + Cell(61583, 'CQ1', '22') + Cell(61583, 'CQ1', '33') + Cell(61583, 'CQ2', '22'));
        Observer.Expect('cells', 'HDC.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;HNX.22=20,B,210,n1@~ph10/0 qc210/20 P20B/220n2;;HNX.33=20,B,210,n1@~ph10/0 qc210/20 P20B/220n2;;HFL.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;HFL.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;CB2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CB2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CQ1.22=10,A~ph10/0 qc110/10 ;;CQ1.33=10,A~ph10/0 qc110/10 ;;CQ2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61583, 'CQ2', '33') + Cell(61583, 'CP', '22') + Cell(61583, 'CP', '33') + Cell(61583, 'CD2', '22') + Cell(61583, 'CD2', '33') + Cell(61583, 'CM2', '22') + Cell(61583, 'CM2', '33') + Cell(61583, 'CI', '22') + Cell(61583, 'CI', '33') + Cell(61583, 'CDC', '22'));
        Observer.Expect('cells', 'CQ2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CP.22=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CP.33=10,A|20,B~ph10/0 qh20/0 qP20B/0;;CD2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CD2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CM2.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220M;;CM2.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220M;;CI.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/115 qc210/20 P20B/215I;;CI.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/115 qc210/20 P20B/215I;;CDC.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinZero_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61583, 'CDC', '33') + Cell(61583, 'CNX', '22') + Cell(61583, 'CNX', '33') + Cell(61583, 'CFL', '22') + Cell(61583, 'CFL', '33') + Cell(61583, 'CH2', '22') + Cell(61583, 'CH2', '33'));
        Observer.Expect('cells', 'CDC.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CNX.22=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 h20/120 qc210/20 P20B/220n2;;CNX.33=10,A,120,n2@|20,B,220,n2@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CFL.22=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/110 qc210/20 P20B/210n1;;CFL.33=10,A,110,n1@|20,B,210,n1@~ph10/0 qc110/10 h20/130 qc210/20 P20B/230n3;;CH2.22=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;CH2.33=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61584, 'N', '-') + Cell(61584, 'N', '-o') + Cell(61584, 'N', '-z') + Cell(61584, 'N', '0') + Cell(61584, 'N', '2') + Cell(61584, 'N', '00') + Cell(61584, 'N', '02') + Cell(61584, 'N', '20') + Cell(61584, 'N', '100') + Cell(61584, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1@~ph10/0 qh20/0 qc210/20 P20B/220n2;;N.20=10,A,110,n1@|20,B,@~ph10/0 qc110/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61584, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@|20,B,210,n1@|30,C,310,n1@~ph10/0 qc110/10 h20/120 qc210/20 h30/210 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61585, 'N', '-') + Cell(61585, 'N', '-o') + Cell(61585, 'N', '-z') + Cell(61585, 'N', '0') + Cell(61585, 'N', '2') + Cell(61585, 'N', '00') + Cell(61585, 'N', '02') + Cell(61585, 'N', '20') + Cell(61585, 'N', '100') + Cell(61585, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A,110,n1|120,n2@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61585, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61586, 'N', '-') + Cell(61586, 'N', '-o') + Cell(61586, 'N', '-z') + Cell(61586, 'N', '0') + Cell(61586, 'N', '2') + Cell(61586, 'N', '00') + Cell(61586, 'N', '02') + Cell(61586, 'N', '20') + Cell(61586, 'N', '100') + Cell(61586, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A,110,n1|120,n2@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61586, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61587, 'N', '-') + Cell(61587, 'N', '-o') + Cell(61587, 'N', '-z') + Cell(61587, 'N', '0') + Cell(61587, 'N', '2') + Cell(61587, 'N', '00') + Cell(61587, 'N', '02') + Cell(61587, 'N', '20') + Cell(61587, 'N', '100') + Cell(61587, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1@~ph10/0 qh20/0 qc210/20 P20B/220n2;;N.20=10,A,110,n1@|20,B,@~ph10/0 qc110/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinOnce_LineOnceMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61587, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@|20,B,210,n1@|30,C,310,n1@~ph10/0 qc110/10 h20/120 qc210/20 h30/210 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61588, 'N', '-') + Cell(61588, 'N', '-o') + Cell(61588, 'N', '-z') + Cell(61588, 'N', '0') + Cell(61588, 'N', '2') + Cell(61588, 'N', '00') + Cell(61588, 'N', '02') + Cell(61588, 'N', '20') + Cell(61588, 'N', '100') + Cell(61588, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1@~ph10/0 qc110/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1@~ph10/0 qh20/0 qc210/20 P20B/220n2;;N.20=10,A,110,n1@|20,B,@~ph10/0 qc110/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinOnce_LineOnceMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61588, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1@|20,B,210,n1@|30,C,310,n1@~ph10/0 qc110/10 h20/120 qc210/20 h30/210 qc310/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61589, 'N', '-') + Cell(61589, 'N', '-o') + Cell(61589, 'N', '-z') + Cell(61589, 'N', '0') + Cell(61589, 'N', '2') + Cell(61589, 'N', '00') + Cell(61589, 'N', '02') + Cell(61589, 'N', '20') + Cell(61589, 'N', '100') + Cell(61589, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A,110,n1|120,n2@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinZero_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61589, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61590, 'N', '-') + Cell(61590, 'N', '-o') + Cell(61590, 'N', '-z') + Cell(61590, 'N', '0') + Cell(61590, 'N', '2') + Cell(61590, 'N', '00') + Cell(61590, 'N', '02') + Cell(61590, 'N', '20') + Cell(61590, 'N', '100') + Cell(61590, 'N', '001'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-o=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.2=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P10A/120n2;;N.00=10,A,@|20,B,@~ph10/0 qh20/0 qP20B/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.20=10,A,110,n1|120,n2@|20,B,@~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;N.100=10,A,110,n1@|20,B,@|30,C,@~ph10/0 qc110/10 h20/110 qh30/110 qP30C/110n1;;N.001=10,A,@|20,B,@|30,C,310,n1@~ph10/0 qh20/0 qh30/0 qc310/30 P30C/310n1;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61590, 'N', '212'));
        Observer.Expect('cells', 'N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Mixed_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61591, 'N', '-') + Cell(61591, 'N', '-z') + Cell(61591, 'N', '0') + Cell(61591, 'N', '02') + Cell(61591, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Mixed_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61592, 'N', '-') + Cell(61592, 'N', '-z') + Cell(61592, 'N', '0') + Cell(61592, 'N', '02') + Cell(61592, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,@~ph10/0 qP20B/0;;N.212=10,A,110,n1|120,n2@~ph10/0 qc110/10 c120/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Mixed_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61593, 'N', '-') + Cell(61593, 'N', '-z') + Cell(61593, 'N', '0') + Cell(61593, 'N', '02') + Cell(61593, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedLinked_VariableText_Mixed_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61594, 'N', '-') + Cell(61594, 'N', '-z') + Cell(61594, 'N', '0') + Cell(61594, 'N', '02') + Cell(61594, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,@|20,B,210,n1|220,n2@~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;N.212=10,A,110,n1|120,n2@|20,B,210,n1@|30,C,310,n1|320,n2@~ph10/0 qc110/10 c120/10 h20/120 qc210/20 h30/210 qc310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadOnceMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61595, 'N', '-') + Cell(61595, 'N', '-z') + Cell(61595, 'N', '0') + Cell(61595, 'N', '02') + Cell(61595, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1@~ph10/0 qc210/10 P20B/220n2;;N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadOnceMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61596, 'N', '-') + Cell(61596, 'N', '-z') + Cell(61596, 'N', '0') + Cell(61596, 'N', '02') + Cell(61596, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1@~ph10/0 qc210/10 P20B/220n2;;N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61597, 'N', '-') + Cell(61597, 'N', '-z') + Cell(61597, 'N', '0') + Cell(61597, 'N', '02') + Cell(61597, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1|220,n2@~ph10/0 qc210/10 c220/10 P20B/220n2;;N.212=10,A,110,n1|120,n2|210,n1|310,n1|320,n2@~ph10/0 qc110/10 c120/10 c210/10 c310/10 c320/10 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadOnceMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61598, 'N', '-') + Cell(61598, 'N', '-z') + Cell(61598, 'N', '0') + Cell(61598, 'N', '02') + Cell(61598, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1@~ph10/0 qc210/10 P20B/220n2;;N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadOnceMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61599, 'N', '-') + Cell(61599, 'N', '-z') + Cell(61599, 'N', '0') + Cell(61599, 'N', '02') + Cell(61599, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1@~ph10/0 qc210/10 P20B/220n2;;N.212=10,A,110,n1@~ph10/0 qc110/10 P20B/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61600, 'N', '-') + Cell(61600, 'N', '-z') + Cell(61600, 'N', '0') + Cell(61600, 'N', '02') + Cell(61600, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1|220,n2@~ph10/0 qc210/10 c220/10 P20B/220n2;;N.212=10,A,110,n1|120,n2|210,n1|310,n1|320,n2@~ph10/0 qc110/10 c120/10 c210/10 c310/10 c320/10 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61601, 'N', '-') + Cell(61601, 'N', '-z') + Cell(61601, 'N', '0') + Cell(61601, 'N', '02') + Cell(61601, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1@|20,B,210,n1@~ph10/0 qc210/10 h20/220 qc210/20 P20B/220n2;;N.212=10,A,110,n1@|20,B,110,n1@|30,C,110,n1@~ph10/0 qc110/10 h20/120 qc110/20 h30/120 qc110/30 P30C/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadUnboundedMinZero_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61602, 'N', '-') + Cell(61602, 'N', '-z') + Cell(61602, 'N', '0') + Cell(61602, 'N', '02') + Cell(61602, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1@|20,B,210,n1@~ph10/0 qc210/10 h20/220 qc210/20 P20B/220n2;;N.212=10,A,110,n1@|20,B,110,n1@|30,C,110,n1@~ph10/0 qc110/10 h20/120 qc110/20 h30/120 qc110/30 P30C/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61603, 'N', '-') + Cell(61603, 'N', '-z') + Cell(61603, 'N', '0') + Cell(61603, 'N', '02') + Cell(61603, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1|220,n2@|20,B,210,n1|220,n2@~ph10/0 qc210/10 c220/10 h20/220 qc210/20 c220/20 P20B/220n2;;N.212=10,A,110,n1|120,n2|210,n1|310,n1|320,n2@|20,B,110,n1|120,n2|210,n1|310,n1|320,n2@|30,C,110,n1|120,n2|210,n1|310,n1|320,n2@~ph10/0 qc110/10 c120/10 c210/10 c310/10 c320/10 h20/320 qc110/20 c120/20 c210/20 c310/20 c320/20 h30/320 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61604, 'N', '-') + Cell(61604, 'N', '-z') + Cell(61604, 'N', '0') + Cell(61604, 'N', '02') + Cell(61604, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1@|20,B,210,n1@~ph10/0 qc210/10 h20/220 qc210/20 P20B/220n2;;N.212=10,A,110,n1@|20,B,110,n1@|30,C,110,n1@~ph10/0 qc110/10 h20/120 qc110/20 h30/120 qc110/30 P30C/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadUnboundedMinOnce_LineOnceMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61605, 'N', '-') + Cell(61605, 'N', '-z') + Cell(61605, 'N', '0') + Cell(61605, 'N', '02') + Cell(61605, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1@|20,B,210,n1@~ph10/0 qc210/10 h20/220 qc210/20 P20B/220n2;;N.212=10,A,110,n1@|20,B,110,n1@|30,C,110,n1@~ph10/0 qc110/10 h20/120 qc110/20 h30/120 qc110/30 P30C/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Fields_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61606, 'N', '-') + Cell(61606, 'N', '-z') + Cell(61606, 'N', '0') + Cell(61606, 'N', '02') + Cell(61606, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1|220,n2@|20,B,210,n1|220,n2@~ph10/0 qc210/10 c220/10 h20/220 qc210/20 c220/20 P20B/220n2;;N.212=10,A,110,n1|120,n2|210,n1|310,n1|320,n2@|20,B,110,n1|120,n2|210,n1|310,n1|320,n2@|30,C,110,n1|120,n2|210,n1|310,n1|320,n2@~ph10/0 qc110/10 c120/10 c210/10 c310/10 c320/10 h20/320 qc110/20 c120/20 c210/20 c310/20 c320/20 h30/320 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Texts_HeadOnceMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61607, 'N', '-') + Cell(61607, 'N', '-z') + Cell(61607, 'N', '0') + Cell(61607, 'N', '02') + Cell(61607, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1|220,n2@~ph10/0 qc210/10 c220/10 P20B/220n2;;N.212=10,A,110,n1|120,n2|210,n1|310,n1|320,n2@~ph10/0 qc110/10 c120/10 c210/10 c310/10 c320/10 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Texts_HeadOnceMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61608, 'N', '-') + Cell(61608, 'N', '-z') + Cell(61608, 'N', '0') + Cell(61608, 'N', '02') + Cell(61608, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1|220,n2@~ph10/0 qc210/10 c220/10 P20B/220n2;;N.212=10,A,110,n1|120,n2|210,n1|310,n1|320,n2@~ph10/0 qc110/10 c120/10 c210/10 c310/10 c320/10 P20B/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Texts_HeadUnboundedMinZero_LineUnboundedMinZero_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61609, 'N', '-') + Cell(61609, 'N', '-z') + Cell(61609, 'N', '0') + Cell(61609, 'N', '02') + Cell(61609, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1|220,n2@|20,B,210,n1|220,n2@~ph10/0 qc210/10 c220/10 h20/220 qc210/20 c220/20 P20B/220n2;;N.212=10,A,110,n1|120,n2|210,n1|310,n1|320,n2@|20,B,110,n1|120,n2|210,n1|310,n1|320,n2@|30,C,110,n1|120,n2|210,n1|310,n1|320,n2@~ph10/0 qc110/10 c120/10 c210/10 c310/10 c320/10 h20/320 qc110/20 c120/20 c210/20 c310/20 c320/20 h30/320 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure NestedUnlinked_VariableText_Texts_HeadUnboundedMinOnce_LineUnboundedMinOnce_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61610, 'N', '-') + Cell(61610, 'N', '-z') + Cell(61610, 'N', '0') + Cell(61610, 'N', '02') + Cell(61610, 'N', '212'));
        Observer.Expect('cells', 'N.-=~pP0/0;;N.-z=~pP0/0;;N.0=10,A,@~ph10/0 qP10A/0;;N.02=10,A,210,n1|220,n2@|20,B,210,n1|220,n2@~ph10/0 qc210/10 c220/10 h20/220 qc210/20 c220/20 P20B/220n2;;N.212=10,A,110,n1|120,n2|210,n1|310,n1|320,n2@|20,B,110,n1|120,n2|210,n1|310,n1|320,n2@|30,C,110,n1|120,n2|210,n1|310,n1|320,n2@~ph10/0 qc110/10 c120/10 c210/10 c310/10 c320/10 h20/320 qc110/20 c120/20 c210/20 c310/20 c320/20 h30/320 qc110/30 c120/30 c210/30 c310/30 c320/30 P30C/320n2;;');
        Observer.Verify();
    end;

    local procedure Cell(Port: Integer; Mode: Text; Data: Text): Text
var
        S: Codeunit "XTSO State";
    begin
        exit(S.RunCell(Port, Mode, Data) + ';;');
    end;
}
