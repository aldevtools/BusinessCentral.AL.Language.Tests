// CLAIM: a text export writes the measured values and separators for every MaxOccurs and MinOccurs of a nested pair.
// Each cell is "<port mode>.<data>=<exported text>~...": the helper "XTSO State" builds it.
codeunit 61903 "LT XTS Occurs B Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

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
