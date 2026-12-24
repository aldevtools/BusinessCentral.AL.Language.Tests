// CLAIM: a TableSeparator or RecordSeparator set in a trigger during the export gives the measured text.
// Each cell is "<port mode>.<data>=<exported text>~...": the helper "XTSA State" builds it.
codeunit 61911 "LT XTS Sep Set Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure S4SLVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'THP1', '22') + Cell(61651, 'THP1', '2') + Cell(61651, 'THP1', '1') + Cell(61651, 'THP1', '0') + Cell(61651, 'THP1', '-') + Cell(61651, 'THP1', '02') + Cell(61651, 'THP1', '20') + Cell(61651, 'THP1', '12') + Cell(61651, 'THG1', '22') + Cell(61651, 'THG1', '2'));
        Observer.Expect('cells', 'THP1.22=10,A!20,B$210,n1!220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THP1.2=10,A$110,n1!120,n2~L21~s ph10/0 qc110/10 c120/10 P10A/120n2;;THP1.1=10,A$110,n1~L14~s ph10/0 qc110/10 P10A/110n1;;THP1.0=10,A$~L8~s ph10/0 qP10A/0;;THP1.-=$~L4~s pqP0/0;;THP1.02=10,A!20,B$210,n1!220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THP1.20=10,A!20,B$~L13~s ph10/0 h20/0 qP20B/0;;THP1.12=10,A!20,B$210,n1!220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG1.22=10,A!20,B$210,n1!220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG1.2=10,A$110,n1!120,n2~L21~ps h10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'THG1', '1') + Cell(61651, 'THG1', '0') + Cell(61651, 'THG1', '-') + Cell(61651, 'THG1', '02') + Cell(61651, 'THG1', '20') + Cell(61651, 'THG1', '12') + Cell(61651, 'THG2', '22') + Cell(61651, 'THG2', '2') + Cell(61651, 'THG2', '1') + Cell(61651, 'THG2', '0'));
        Observer.Expect('cells', 'THG1.1=10,A$110,n1~L14~ps h10/0 qc110/10 P10A/110n1;;THG1.0=10,A$~L8~ps h10/0 qP10A/0;;THG1.-=@~L4~pqP0/0;;THG1.02=10,A!20,B$210,n1!220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG1.20=10,A!20,B$~L13~ps h10/0 h20/0 qP20B/0;;THG1.12=10,A!20,B$210,n1!220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG2.22=10,A!20,B$210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;THG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;THG2.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'THG2', '-') + Cell(61651, 'THG2', '02') + Cell(61651, 'THG2', '20') + Cell(61651, 'THG2', '12') + Cell(61651, 'THF1', '22') + Cell(61651, 'THF1', '2') + Cell(61651, 'THF1', '1') + Cell(61651, 'THF1', '0') + Cell(61651, 'THF1', '-') + Cell(61651, 'THF1', '02'));
        Observer.Expect('cells', 'THG2.-=@~L4~pqP0/0;;THG2.02=10,A!20,B$210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THG2.20=10,A!20,B$~L13~ph10/0 s h20/0 qP20B/0;;THG2.12=10,A!20,B$210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THF1.22=10,A!20,B$210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THF1.2=10,A$110,n1!120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;THF1.1=10,A$110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;THF1.0=10,A$~L8~ph10/0 s qP10A/0;;THF1.-=@~L4~pqP0/0;;THF1.02=10,A!20,B$210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'THF1', '20') + Cell(61651, 'THF1', '12') + Cell(61651, 'THF2', '22') + Cell(61651, 'THF2', '2') + Cell(61651, 'THF2', '1') + Cell(61651, 'THF2', '0') + Cell(61651, 'THF2', '-') + Cell(61651, 'THF2', '02') + Cell(61651, 'THF2', '20') + Cell(61651, 'THF2', '12'));
        Observer.Expect('cells', 'THF1.20=10,A!20,B$~L13~ph10/0 s h20/0 qP20B/0;;THF1.12=10,A!20,B$210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THF2.22=10,A!20,B$210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;THF2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;THF2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;THF2.0=10,A@~L8~ph10/0 qP10A/0;;THF2.-=@~L4~pqP0/0;;THF2.02=10,A!20,B$210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;THF2.20=10,A!20,B$~L13~ph10/0 h20/0 s qP20B/0;;THF2.12=10,A!20,B$210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'TCP1', '22') + Cell(61651, 'TCP1', '2') + Cell(61651, 'TCP1', '1') + Cell(61651, 'TCP1', '0') + Cell(61651, 'TCP1', '-') + Cell(61651, 'TCP1', '02') + Cell(61651, 'TCP1', '20') + Cell(61651, 'TCP1', '12') + Cell(61651, 'TCP2', '22') + Cell(61651, 'TCP2', '2'));
        Observer.Expect('cells', 'TCP1.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;TCP1.2=10,A@110,n1!120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;TCP1.1=10,A@110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;TCP1.0=10,A@~L8~ph10/0 s qP10A/0;;TCP1.-=@~L4~ps qP0/0;;TCP1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;TCP1.20=10,A!20,B@~L13~ph10/0 h20/0 s qP20B/0;;TCP1.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;TCP2.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCP2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'TCP2', '1') + Cell(61651, 'TCP2', '0') + Cell(61651, 'TCP2', '-') + Cell(61651, 'TCP2', '02') + Cell(61651, 'TCP2', '20') + Cell(61651, 'TCP2', '12') + Cell(61651, 'TCG1', '22') + Cell(61651, 'TCG1', '2') + Cell(61651, 'TCG1', '1') + Cell(61651, 'TCG1', '0'));
        Observer.Expect('cells', 'TCP2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;TCP2.0=10,A@~L8~ph10/0 qP10A/0;;TCP2.-=@~L4~pqP0/0;;TCP2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCP2.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;TCP2.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCG1.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;TCG1.2=10,A@110,n1!120,n2~L21~ph10/0 qs c110/10 c120/10 P10A/120n2;;TCG1.1=10,A@110,n1~L14~ph10/0 qs c110/10 P10A/110n1;;TCG1.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'TCG1', '-') + Cell(61651, 'TCG1', '02') + Cell(61651, 'TCG1', '20') + Cell(61651, 'TCG1', '12') + Cell(61651, 'TCG2', '22') + Cell(61651, 'TCG2', '2') + Cell(61651, 'TCG2', '1') + Cell(61651, 'TCG2', '0') + Cell(61651, 'TCG2', '-') + Cell(61651, 'TCG2', '02'));
        Observer.Expect('cells', 'TCG1.-=@~L4~pqP0/0;;TCG1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;TCG1.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;TCG1.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;TCG2.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;TCG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;TCG2.0=10,A@~L8~ph10/0 qP10A/0;;TCG2.-=@~L4~pqP0/0;;TCG2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'TCG2', '20') + Cell(61651, 'TCG2', '12') + Cell(61651, 'TCG3', '22') + Cell(61651, 'TCG3', '2') + Cell(61651, 'TCG3', '1') + Cell(61651, 'TCG3', '0') + Cell(61651, 'TCG3', '-') + Cell(61651, 'TCG3', '02') + Cell(61651, 'TCG3', '20') + Cell(61651, 'TCG3', '12'));
        Observer.Expect('cells', 'TCG2.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;TCG2.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCG3.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCG3.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;TCG3.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;TCG3.0=10,A@~L8~ph10/0 qP10A/0;;TCG3.-=@~L4~pqP0/0;;TCG3.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCG3.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;TCG3.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'TCF1', '22') + Cell(61651, 'TCF1', '2') + Cell(61651, 'TCF1', '1') + Cell(61651, 'TCF1', '0') + Cell(61651, 'TCF1', '-') + Cell(61651, 'TCF1', '02') + Cell(61651, 'TCF1', '20') + Cell(61651, 'TCF1', '12') + Cell(61651, 'TCF2', '22') + Cell(61651, 'TCF2', '2'));
        Observer.Expect('cells', 'TCF1.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCF1.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;TCF1.1=10,A@110,n1~L14~ph10/0 qc110/10 s P10A/110n1;;TCF1.0=10,A@~L8~ph10/0 qP10A/0;;TCF1.-=@~L4~pqP0/0;;TCF1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCF1.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;TCF1.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCF2.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;TCF2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 s P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'TCF2', '1') + Cell(61651, 'TCF2', '0') + Cell(61651, 'TCF2', '-') + Cell(61651, 'TCF2', '02') + Cell(61651, 'TCF2', '20') + Cell(61651, 'TCF2', '12') + Cell(61651, 'EHP1', '22') + Cell(61651, 'EHP1', '2') + Cell(61651, 'EHP1', '1') + Cell(61651, 'EHP1', '0'));
        Observer.Expect('cells', 'TCF2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;TCF2.0=10,A@~L8~ph10/0 qP10A/0;;TCF2.-=@~L4~pqP0/0;;TCF2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;TCF2.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;TCF2.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;EHP1.22=10,A!20,B!210,n1!220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHP1.2=10,A!110,n1!120,n2~L21~s ph10/0 qc110/10 c120/10 P10A/120n2;;EHP1.1=10,A!110,n1~L14~s ph10/0 qc110/10 P10A/110n1;;EHP1.0=10,A~L7~s ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'EHP1', '-') + Cell(61651, 'EHP1', '02') + Cell(61651, 'EHP1', '20') + Cell(61651, 'EHP1', '12') + Cell(61651, 'EHG1', '22') + Cell(61651, 'EHG1', '2') + Cell(61651, 'EHG1', '1') + Cell(61651, 'EHG1', '0') + Cell(61651, 'EHG1', '-') + Cell(61651, 'EHG1', '02'));
        Observer.Expect('cells', 'EHP1.-=~L3~s pqP0/0;;EHP1.02=10,A!20,B!210,n1!220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHP1.20=10,A!20,B~L12~s ph10/0 h20/0 qP20B/0;;EHP1.12=10,A!20,B!210,n1!220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHG1.22=10,A!20,B!210,n1!220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHG1.2=10,A!110,n1!120,n2~L21~ps h10/0 qc110/10 c120/10 P10A/120n2;;EHG1.1=10,A!110,n1~L14~ps h10/0 qc110/10 P10A/110n1;;EHG1.0=10,A~L7~ps h10/0 qP10A/0;;EHG1.-=@~L4~pqP0/0;;EHG1.02=10,A!20,B!210,n1!220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data11_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'EHG1', '20') + Cell(61651, 'EHG1', '12') + Cell(61651, 'EHG2', '22') + Cell(61651, 'EHG2', '2') + Cell(61651, 'EHG2', '1') + Cell(61651, 'EHG2', '0') + Cell(61651, 'EHG2', '-') + Cell(61651, 'EHG2', '02') + Cell(61651, 'EHG2', '20') + Cell(61651, 'EHG2', '12'));
        Observer.Expect('cells', 'EHG1.20=10,A!20,B~L12~ps h10/0 h20/0 qP20B/0;;EHG1.12=10,A!20,B!210,n1!220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHG2.22=10,A!20,B!210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;EHG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;EHG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;EHG2.0=10,A@~L8~ph10/0 qP10A/0;;EHG2.-=@~L4~pqP0/0;;EHG2.02=10,A!20,B!210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;EHG2.20=10,A!20,B~L12~ph10/0 s h20/0 qP20B/0;;EHG2.12=10,A!20,B!210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data12_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'ECP1', '22') + Cell(61651, 'ECP1', '2') + Cell(61651, 'ECP1', '1') + Cell(61651, 'ECP1', '0') + Cell(61651, 'ECP1', '-') + Cell(61651, 'ECP1', '02') + Cell(61651, 'ECP1', '20') + Cell(61651, 'ECP1', '12') + Cell(61651, 'ECP2', '22') + Cell(61651, 'ECP2', '2'));
        Observer.Expect('cells', 'ECP1.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;ECP1.2=10,A@110,n1!120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;ECP1.1=10,A@110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;ECP1.0=10,A@~L8~ph10/0 s qP10A/0;;ECP1.-=@~L4~ps qP0/0;;ECP1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;ECP1.20=10,A!20,B@~L13~ph10/0 h20/0 s qP20B/0;;ECP1.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;ECP2.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECP2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data13_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'ECP2', '1') + Cell(61651, 'ECP2', '0') + Cell(61651, 'ECP2', '-') + Cell(61651, 'ECP2', '02') + Cell(61651, 'ECP2', '20') + Cell(61651, 'ECP2', '12') + Cell(61651, 'ECG1', '22') + Cell(61651, 'ECG1', '2') + Cell(61651, 'ECG1', '1') + Cell(61651, 'ECG1', '0'));
        Observer.Expect('cells', 'ECP2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;ECP2.0=10,A@~L8~ph10/0 qP10A/0;;ECP2.-=@~L4~pqP0/0;;ECP2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECP2.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;ECP2.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECG1.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;ECG1.2=10,A@110,n1!120,n2~L21~ph10/0 qs c110/10 c120/10 P10A/120n2;;ECG1.1=10,A@110,n1~L14~ph10/0 qs c110/10 P10A/110n1;;ECG1.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data14_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'ECG1', '-') + Cell(61651, 'ECG1', '02') + Cell(61651, 'ECG1', '20') + Cell(61651, 'ECG1', '12') + Cell(61651, 'ECG2', '22') + Cell(61651, 'ECG2', '2') + Cell(61651, 'ECG2', '1') + Cell(61651, 'ECG2', '0') + Cell(61651, 'ECG2', '-') + Cell(61651, 'ECG2', '02'));
        Observer.Expect('cells', 'ECG1.-=@~L4~pqP0/0;;ECG1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;ECG1.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;ECG1.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;ECG2.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;ECG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;ECG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;ECG2.0=10,A@~L8~ph10/0 qP10A/0;;ECG2.-=@~L4~pqP0/0;;ECG2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data15_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'ECG2', '20') + Cell(61651, 'ECG2', '12') + Cell(61651, 'ECG3', '22') + Cell(61651, 'ECG3', '2') + Cell(61651, 'ECG3', '1') + Cell(61651, 'ECG3', '0') + Cell(61651, 'ECG3', '-') + Cell(61651, 'ECG3', '02') + Cell(61651, 'ECG3', '20') + Cell(61651, 'ECG3', '12'));
        Observer.Expect('cells', 'ECG2.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;ECG2.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;ECG3.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECG3.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;ECG3.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;ECG3.0=10,A@~L8~ph10/0 qP10A/0;;ECG3.-=@~L4~pqP0/0;;ECG3.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECG3.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;ECG3.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data16_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RHP1', '22') + Cell(61651, 'RHP1', '2') + Cell(61651, 'RHP1', '1') + Cell(61651, 'RHP1', '0') + Cell(61651, 'RHP1', '-') + Cell(61651, 'RHP1', '02') + Cell(61651, 'RHP1', '20') + Cell(61651, 'RHP1', '12') + Cell(61651, 'RHG1', '22') + Cell(61651, 'RHG1', '2'));
        Observer.Expect('cells', 'RHP1.22=10,A$20,B@210,n1$220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHP1.2=10,A@110,n1$120,n2~L21~s ph10/0 qc110/10 c120/10 P10A/120n2;;RHP1.1=10,A@110,n1~L14~s ph10/0 qc110/10 P10A/110n1;;RHP1.0=10,A@~L8~s ph10/0 qP10A/0;;RHP1.-=@~L4~s pqP0/0;;RHP1.02=10,A$20,B@210,n1$220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHP1.20=10,A$20,B@~L13~s ph10/0 h20/0 qP20B/0;;RHP1.12=10,A$20,B@210,n1$220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG1.22=10,A$20,B@210,n1$220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG1.2=10,A@110,n1$120,n2~L21~ps h10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data17_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RHG1', '1') + Cell(61651, 'RHG1', '0') + Cell(61651, 'RHG1', '-') + Cell(61651, 'RHG1', '02') + Cell(61651, 'RHG1', '20') + Cell(61651, 'RHG1', '12') + Cell(61651, 'RHG2', '22') + Cell(61651, 'RHG2', '2') + Cell(61651, 'RHG2', '1') + Cell(61651, 'RHG2', '0'));
        Observer.Expect('cells', 'RHG1.1=10,A@110,n1~L14~ps h10/0 qc110/10 P10A/110n1;;RHG1.0=10,A@~L8~ps h10/0 qP10A/0;;RHG1.-=@~L4~pqP0/0;;RHG1.02=10,A$20,B@210,n1$220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG1.20=10,A$20,B@~L13~ps h10/0 h20/0 qP20B/0;;RHG1.12=10,A$20,B@210,n1$220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG2.22=10,A!20,B@210,n1$220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;RHG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RHG2.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data18_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RHG2', '-') + Cell(61651, 'RHG2', '02') + Cell(61651, 'RHG2', '20') + Cell(61651, 'RHG2', '12') + Cell(61651, 'RHF1', '22') + Cell(61651, 'RHF1', '2') + Cell(61651, 'RHF1', '1') + Cell(61651, 'RHF1', '0') + Cell(61651, 'RHF1', '-') + Cell(61651, 'RHF1', '02'));
        Observer.Expect('cells', 'RHG2.-=@~L4~pqP0/0;;RHG2.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHG2.20=10,A!20,B@~L13~ph10/0 s h20/0 qP20B/0;;RHG2.12=10,A!20,B@210,n1$220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHF1.22=10,A$20,B@210,n1$220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHF1.2=10,A@110,n1$120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;RHF1.1=10,A@110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;RHF1.0=10,A@~L8~ph10/0 s qP10A/0;;RHF1.-=@~L4~pqP0/0;;RHF1.02=10,A$20,B@210,n1$220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data19_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RHF1', '20') + Cell(61651, 'RHF1', '12') + Cell(61651, 'RHF2', '22') + Cell(61651, 'RHF2', '2') + Cell(61651, 'RHF2', '1') + Cell(61651, 'RHF2', '0') + Cell(61651, 'RHF2', '-') + Cell(61651, 'RHF2', '02') + Cell(61651, 'RHF2', '20') + Cell(61651, 'RHF2', '12'));
        Observer.Expect('cells', 'RHF1.20=10,A$20,B@~L13~ph10/0 s h20/0 qP20B/0;;RHF1.12=10,A$20,B@210,n1$220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHF2.22=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RHF2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;RHF2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RHF2.0=10,A@~L8~ph10/0 qP10A/0;;RHF2.-=@~L4~pqP0/0;;RHF2.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RHF2.20=10,A!20,B@~L13~ph10/0 h20/0 s qP20B/0;;RHF2.12=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data20_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RCP1', '22') + Cell(61651, 'RCP1', '2') + Cell(61651, 'RCP1', '1') + Cell(61651, 'RCP1', '0') + Cell(61651, 'RCP1', '-') + Cell(61651, 'RCP1', '02') + Cell(61651, 'RCP1', '20') + Cell(61651, 'RCP1', '12') + Cell(61651, 'RCP2', '22') + Cell(61651, 'RCP2', '2'));
        Observer.Expect('cells', 'RCP1.22=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RCP1.2=10,A@110,n1$120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;RCP1.1=10,A@110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;RCP1.0=10,A@~L8~ph10/0 s qP10A/0;;RCP1.-=@~L4~ps qP0/0;;RCP1.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RCP1.20=10,A!20,B@~L13~ph10/0 h20/0 s qP20B/0;;RCP1.12=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RCP2.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCP2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data21_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RCP2', '1') + Cell(61651, 'RCP2', '0') + Cell(61651, 'RCP2', '-') + Cell(61651, 'RCP2', '02') + Cell(61651, 'RCP2', '20') + Cell(61651, 'RCP2', '12') + Cell(61651, 'RCG1', '22') + Cell(61651, 'RCG1', '2') + Cell(61651, 'RCG1', '1') + Cell(61651, 'RCG1', '0'));
        Observer.Expect('cells', 'RCP2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RCP2.0=10,A@~L8~ph10/0 qP10A/0;;RCP2.-=@~L4~pqP0/0;;RCP2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCP2.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;RCP2.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCG1.22=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;RCG1.2=10,A@110,n1$120,n2~L21~ph10/0 qs c110/10 c120/10 P10A/120n2;;RCG1.1=10,A@110,n1~L14~ph10/0 qs c110/10 P10A/110n1;;RCG1.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data22_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RCG1', '-') + Cell(61651, 'RCG1', '02') + Cell(61651, 'RCG1', '20') + Cell(61651, 'RCG1', '12') + Cell(61651, 'RCG2', '22') + Cell(61651, 'RCG2', '2') + Cell(61651, 'RCG2', '1') + Cell(61651, 'RCG2', '0') + Cell(61651, 'RCG2', '-') + Cell(61651, 'RCG2', '02'));
        Observer.Expect('cells', 'RCG1.-=@~L4~pqP0/0;;RCG1.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;RCG1.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;RCG1.12=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;RCG2.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;RCG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RCG2.0=10,A@~L8~ph10/0 qP10A/0;;RCG2.-=@~L4~pqP0/0;;RCG2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data23_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RCG2', '20') + Cell(61651, 'RCG2', '12') + Cell(61651, 'RCG3', '22') + Cell(61651, 'RCG3', '2') + Cell(61651, 'RCG3', '1') + Cell(61651, 'RCG3', '0') + Cell(61651, 'RCG3', '-') + Cell(61651, 'RCG3', '02') + Cell(61651, 'RCG3', '20') + Cell(61651, 'RCG3', '12'));
        Observer.Expect('cells', 'RCG2.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;RCG2.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCG3.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCG3.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;RCG3.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RCG3.0=10,A@~L8~ph10/0 qP10A/0;;RCG3.-=@~L4~pqP0/0;;RCG3.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCG3.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;RCG3.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data24_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RCF1', '22') + Cell(61651, 'RCF1', '2') + Cell(61651, 'RCF1', '1') + Cell(61651, 'RCF1', '0') + Cell(61651, 'RCF1', '-') + Cell(61651, 'RCF1', '02') + Cell(61651, 'RCF1', '20') + Cell(61651, 'RCF1', '12') + Cell(61651, 'RCF2', '22') + Cell(61651, 'RCF2', '2'));
        Observer.Expect('cells', 'RCF1.22=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCF1.2=10,A@110,n1$120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;RCF1.1=10,A@110,n1~L14~ph10/0 qc110/10 s P10A/110n1;;RCF1.0=10,A@~L8~ph10/0 qP10A/0;;RCF1.-=@~L4~pqP0/0;;RCF1.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCF1.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;RCF1.12=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCF2.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;RCF2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 s P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data25_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61651, 'RCF2', '1') + Cell(61651, 'RCF2', '0') + Cell(61651, 'RCF2', '-') + Cell(61651, 'RCF2', '02') + Cell(61651, 'RCF2', '20') + Cell(61651, 'RCF2', '12'));
        Observer.Expect('cells', 'RCF2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RCF2.0=10,A@~L8~ph10/0 qP10A/0;;RCF2.-=@~L4~pqP0/0;;RCF2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;RCF2.20=10,A!20,B@~L13~ph10/0 h20/0 qP20B/0;;RCF2.12=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'THP1', '22') + Cell(61652, 'THP1', '2') + Cell(61652, 'THP1', '1') + Cell(61652, 'THP1', '0') + Cell(61652, 'THP1', '-') + Cell(61652, 'THP1', '02') + Cell(61652, 'THP1', '20') + Cell(61652, 'THP1', '12') + Cell(61652, 'THG1', '22') + Cell(61652, 'THG1', '2'));
        Observer.Expect('cells', 'THP1.22=10,A!20,B$110,n1!120,n2!210,n1!220,n2~L40~s ph10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;THP1.2=10,A$110,n1!120,n2~L21~s ph10/0 qc110/10 c120/10 P10A/120n2;;THP1.1=10,A$110,n1~L14~s ph10/0 qc110/10 P10A/110n1;;THP1.0=10,A$~L8~s ph10/0 qP10A/0;;THP1.-=$~L4~s pqP0/0;;THP1.02=10,A!20,B$210,n1!220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THP1.20=10,A!20,B$110,n1!120,n2~L26~s ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;THP1.12=10,A!20,B$110,n1!210,n1!220,n2~L33~s ph10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;THG1.22=10,A!20,B$110,n1!120,n2!210,n1!220,n2~L40~ps h10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;THG1.2=10,A$110,n1!120,n2~L21~ps h10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'THG1', '1') + Cell(61652, 'THG1', '0') + Cell(61652, 'THG1', '-') + Cell(61652, 'THG1', '02') + Cell(61652, 'THG1', '20') + Cell(61652, 'THG1', '12') + Cell(61652, 'THG2', '22') + Cell(61652, 'THG2', '2') + Cell(61652, 'THG2', '1') + Cell(61652, 'THG2', '0'));
        Observer.Expect('cells', 'THG1.1=10,A$110,n1~L14~ps h10/0 qc110/10 P10A/110n1;;THG1.0=10,A$~L8~ps h10/0 qP10A/0;;THG1.-=@~L4~pqP0/0;;THG1.02=10,A!20,B$210,n1!220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG1.20=10,A!20,B$110,n1!120,n2~L26~ps h10/0 h20/0 qc110/20 c120/20 P20B/120n2;;THG1.12=10,A!20,B$110,n1!210,n1!220,n2~L33~ps h10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;THG2.22=10,A!20,B$110,n1!120,n2!210,n1!220,n2~L40~ph10/0 s h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;THG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;THG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;THG2.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'THG2', '-') + Cell(61652, 'THG2', '02') + Cell(61652, 'THG2', '20') + Cell(61652, 'THG2', '12') + Cell(61652, 'THF1', '22') + Cell(61652, 'THF1', '2') + Cell(61652, 'THF1', '1') + Cell(61652, 'THF1', '0') + Cell(61652, 'THF1', '-') + Cell(61652, 'THF1', '02'));
        Observer.Expect('cells', 'THG2.-=@~L4~pqP0/0;;THG2.02=10,A!20,B$210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THG2.20=10,A!20,B$110,n1!120,n2~L26~ph10/0 s h20/0 qc110/20 c120/20 P20B/120n2;;THG2.12=10,A!20,B$110,n1!210,n1!220,n2~L33~ph10/0 s h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;THF1.22=10,A!20,B$110,n1!120,n2!210,n1!220,n2~L40~ph10/0 s h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;THF1.2=10,A$110,n1!120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;THF1.1=10,A$110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;THF1.0=10,A$~L8~ph10/0 s qP10A/0;;THF1.-=@~L4~pqP0/0;;THF1.02=10,A!20,B$210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'THF1', '20') + Cell(61652, 'THF1', '12') + Cell(61652, 'THF2', '22') + Cell(61652, 'THF2', '2') + Cell(61652, 'THF2', '1') + Cell(61652, 'THF2', '0') + Cell(61652, 'THF2', '-') + Cell(61652, 'THF2', '02') + Cell(61652, 'THF2', '20') + Cell(61652, 'THF2', '12'));
        Observer.Expect('cells', 'THF1.20=10,A!20,B$110,n1!120,n2~L26~ph10/0 s h20/0 qc110/20 c120/20 P20B/120n2;;THF1.12=10,A!20,B$110,n1!210,n1!220,n2~L33~ph10/0 s h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;THF2.22=10,A!20,B$110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 s qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;THF2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;THF2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;THF2.0=10,A@~L8~ph10/0 qP10A/0;;THF2.-=@~L4~pqP0/0;;THF2.02=10,A!20,B$210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;THF2.20=10,A!20,B$110,n1!120,n2~L26~ph10/0 h20/0 s qc110/20 c120/20 P20B/120n2;;THF2.12=10,A!20,B$110,n1!210,n1!220,n2~L33~ph10/0 h20/0 s qc110/20 c210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'TCP1', '22') + Cell(61652, 'TCP1', '2') + Cell(61652, 'TCP1', '1') + Cell(61652, 'TCP1', '0') + Cell(61652, 'TCP1', '-') + Cell(61652, 'TCP1', '02') + Cell(61652, 'TCP1', '20') + Cell(61652, 'TCP1', '12') + Cell(61652, 'TCP2', '22') + Cell(61652, 'TCP2', '2'));
        Observer.Expect('cells', 'TCP1.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 s qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;TCP1.2=10,A@110,n1!120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;TCP1.1=10,A@110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;TCP1.0=10,A@~L8~ph10/0 s qP10A/0;;TCP1.-=@~L4~ps qP0/0;;TCP1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;TCP1.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 s qc110/20 c120/20 P20B/120n2;;TCP1.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 s qc110/20 c210/20 c220/20 P20B/220n2;;TCP2.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;TCP2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'TCP2', '1') + Cell(61652, 'TCP2', '0') + Cell(61652, 'TCP2', '-') + Cell(61652, 'TCP2', '02') + Cell(61652, 'TCP2', '20') + Cell(61652, 'TCP2', '12') + Cell(61652, 'TCG1', '22') + Cell(61652, 'TCG1', '2') + Cell(61652, 'TCG1', '1') + Cell(61652, 'TCG1', '0'));
        Observer.Expect('cells', 'TCP2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;TCP2.0=10,A@~L8~ph10/0 qP10A/0;;TCP2.-=@~L4~pqP0/0;;TCP2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCP2.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;TCP2.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;TCG1.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qs c110/20 c120/20 c210/20 c220/20 P20B/220n2;;TCG1.2=10,A@110,n1!120,n2~L21~ph10/0 qs c110/10 c120/10 P10A/120n2;;TCG1.1=10,A@110,n1~L14~ph10/0 qs c110/10 P10A/110n1;;TCG1.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'TCG1', '-') + Cell(61652, 'TCG1', '02') + Cell(61652, 'TCG1', '20') + Cell(61652, 'TCG1', '12') + Cell(61652, 'TCG2', '22') + Cell(61652, 'TCG2', '2') + Cell(61652, 'TCG2', '1') + Cell(61652, 'TCG2', '0') + Cell(61652, 'TCG2', '-') + Cell(61652, 'TCG2', '02'));
        Observer.Expect('cells', 'TCG1.-=@~L4~pqP0/0;;TCG1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;TCG1.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qs c110/20 c120/20 P20B/120n2;;TCG1.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qs c110/20 c210/20 c220/20 P20B/220n2;;TCG2.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 s c120/20 c210/20 c220/20 P20B/220n2;;TCG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;TCG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;TCG2.0=10,A@~L8~ph10/0 qP10A/0;;TCG2.-=@~L4~pqP0/0;;TCG2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'TCG2', '20') + Cell(61652, 'TCG2', '12') + Cell(61652, 'TCG3', '22') + Cell(61652, 'TCG3', '2') + Cell(61652, 'TCG3', '1') + Cell(61652, 'TCG3', '0') + Cell(61652, 'TCG3', '-') + Cell(61652, 'TCG3', '02') + Cell(61652, 'TCG3', '20') + Cell(61652, 'TCG3', '12'));
        Observer.Expect('cells', 'TCG2.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 s c120/20 P20B/120n2;;TCG2.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 s c210/20 c220/20 P20B/220n2;;TCG3.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 c120/20 s c210/20 c220/20 P20B/220n2;;TCG3.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;TCG3.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;TCG3.0=10,A@~L8~ph10/0 qP10A/0;;TCG3.-=@~L4~pqP0/0;;TCG3.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCG3.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;TCG3.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 c210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'TCF1', '22') + Cell(61652, 'TCF1', '2') + Cell(61652, 'TCF1', '1') + Cell(61652, 'TCF1', '0') + Cell(61652, 'TCF1', '-') + Cell(61652, 'TCF1', '02') + Cell(61652, 'TCF1', '20') + Cell(61652, 'TCF1', '12') + Cell(61652, 'TCF2', '22') + Cell(61652, 'TCF2', '2'));
        Observer.Expect('cells', 'TCF1.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 s c120/20 c210/20 c220/20 P20B/220n2;;TCF1.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;TCF1.1=10,A@110,n1~L14~ph10/0 qc110/10 s P10A/110n1;;TCF1.0=10,A@~L8~ph10/0 qP10A/0;;TCF1.-=@~L4~pqP0/0;;TCF1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCF1.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 s c120/20 P20B/120n2;;TCF1.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 s c210/20 c220/20 P20B/220n2;;TCF2.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 c120/20 s c210/20 c220/20 P20B/220n2;;TCF2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 s P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'TCF2', '1') + Cell(61652, 'TCF2', '0') + Cell(61652, 'TCF2', '-') + Cell(61652, 'TCF2', '02') + Cell(61652, 'TCF2', '20') + Cell(61652, 'TCF2', '12') + Cell(61652, 'EHP1', '22') + Cell(61652, 'EHP1', '2') + Cell(61652, 'EHP1', '1') + Cell(61652, 'EHP1', '0'));
        Observer.Expect('cells', 'TCF2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;TCF2.0=10,A@~L8~ph10/0 qP10A/0;;TCF2.-=@~L4~pqP0/0;;TCF2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;TCF2.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 c120/20 s P20B/120n2;;TCF2.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 c210/20 s c220/20 P20B/220n2;;EHP1.22=10,A!20,B!110,n1!120,n2!210,n1!220,n2~L40~s ph10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;EHP1.2=10,A!110,n1!120,n2~L21~s ph10/0 qc110/10 c120/10 P10A/120n2;;EHP1.1=10,A!110,n1~L14~s ph10/0 qc110/10 P10A/110n1;;EHP1.0=10,A~L7~s ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'EHP1', '-') + Cell(61652, 'EHP1', '02') + Cell(61652, 'EHP1', '20') + Cell(61652, 'EHP1', '12') + Cell(61652, 'EHG1', '22') + Cell(61652, 'EHG1', '2') + Cell(61652, 'EHG1', '1') + Cell(61652, 'EHG1', '0') + Cell(61652, 'EHG1', '-') + Cell(61652, 'EHG1', '02'));
        Observer.Expect('cells', 'EHP1.-=~L3~s pqP0/0;;EHP1.02=10,A!20,B!210,n1!220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHP1.20=10,A!20,B!110,n1!120,n2~L26~s ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;EHP1.12=10,A!20,B!110,n1!210,n1!220,n2~L33~s ph10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;EHG1.22=10,A!20,B!110,n1!120,n2!210,n1!220,n2~L40~ps h10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;EHG1.2=10,A!110,n1!120,n2~L21~ps h10/0 qc110/10 c120/10 P10A/120n2;;EHG1.1=10,A!110,n1~L14~ps h10/0 qc110/10 P10A/110n1;;EHG1.0=10,A~L7~ps h10/0 qP10A/0;;EHG1.-=@~L4~pqP0/0;;EHG1.02=10,A!20,B!210,n1!220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data11_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'EHG1', '20') + Cell(61652, 'EHG1', '12') + Cell(61652, 'EHG2', '22') + Cell(61652, 'EHG2', '2') + Cell(61652, 'EHG2', '1') + Cell(61652, 'EHG2', '0') + Cell(61652, 'EHG2', '-') + Cell(61652, 'EHG2', '02') + Cell(61652, 'EHG2', '20') + Cell(61652, 'EHG2', '12'));
        Observer.Expect('cells', 'EHG1.20=10,A!20,B!110,n1!120,n2~L26~ps h10/0 h20/0 qc110/20 c120/20 P20B/120n2;;EHG1.12=10,A!20,B!110,n1!210,n1!220,n2~L33~ps h10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;EHG2.22=10,A!20,B!110,n1!120,n2!210,n1!220,n2~L40~ph10/0 s h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;EHG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;EHG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;EHG2.0=10,A@~L8~ph10/0 qP10A/0;;EHG2.-=@~L4~pqP0/0;;EHG2.02=10,A!20,B!210,n1!220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;EHG2.20=10,A!20,B!110,n1!120,n2~L26~ph10/0 s h20/0 qc110/20 c120/20 P20B/120n2;;EHG2.12=10,A!20,B!110,n1!210,n1!220,n2~L33~ph10/0 s h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data12_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'ECP1', '22') + Cell(61652, 'ECP1', '2') + Cell(61652, 'ECP1', '1') + Cell(61652, 'ECP1', '0') + Cell(61652, 'ECP1', '-') + Cell(61652, 'ECP1', '02') + Cell(61652, 'ECP1', '20') + Cell(61652, 'ECP1', '12') + Cell(61652, 'ECP2', '22') + Cell(61652, 'ECP2', '2'));
        Observer.Expect('cells', 'ECP1.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 s qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;ECP1.2=10,A@110,n1!120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;ECP1.1=10,A@110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;ECP1.0=10,A@~L8~ph10/0 s qP10A/0;;ECP1.-=@~L4~ps qP0/0;;ECP1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;ECP1.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 s qc110/20 c120/20 P20B/120n2;;ECP1.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 s qc110/20 c210/20 c220/20 P20B/220n2;;ECP2.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;ECP2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data13_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'ECP2', '1') + Cell(61652, 'ECP2', '0') + Cell(61652, 'ECP2', '-') + Cell(61652, 'ECP2', '02') + Cell(61652, 'ECP2', '20') + Cell(61652, 'ECP2', '12') + Cell(61652, 'ECG1', '22') + Cell(61652, 'ECG1', '2') + Cell(61652, 'ECG1', '1') + Cell(61652, 'ECG1', '0'));
        Observer.Expect('cells', 'ECP2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;ECP2.0=10,A@~L8~ph10/0 qP10A/0;;ECP2.-=@~L4~pqP0/0;;ECP2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECP2.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;ECP2.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;ECG1.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qs c110/20 c120/20 c210/20 c220/20 P20B/220n2;;ECG1.2=10,A@110,n1!120,n2~L21~ph10/0 qs c110/10 c120/10 P10A/120n2;;ECG1.1=10,A@110,n1~L14~ph10/0 qs c110/10 P10A/110n1;;ECG1.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data14_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'ECG1', '-') + Cell(61652, 'ECG1', '02') + Cell(61652, 'ECG1', '20') + Cell(61652, 'ECG1', '12') + Cell(61652, 'ECG2', '22') + Cell(61652, 'ECG2', '2') + Cell(61652, 'ECG2', '1') + Cell(61652, 'ECG2', '0') + Cell(61652, 'ECG2', '-') + Cell(61652, 'ECG2', '02'));
        Observer.Expect('cells', 'ECG1.-=@~L4~pqP0/0;;ECG1.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;ECG1.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qs c110/20 c120/20 P20B/120n2;;ECG1.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qs c110/20 c210/20 c220/20 P20B/220n2;;ECG2.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 s c120/20 c210/20 c220/20 P20B/220n2;;ECG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;ECG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;ECG2.0=10,A@~L8~ph10/0 qP10A/0;;ECG2.-=@~L4~pqP0/0;;ECG2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data15_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'ECG2', '20') + Cell(61652, 'ECG2', '12') + Cell(61652, 'ECG3', '22') + Cell(61652, 'ECG3', '2') + Cell(61652, 'ECG3', '1') + Cell(61652, 'ECG3', '0') + Cell(61652, 'ECG3', '-') + Cell(61652, 'ECG3', '02') + Cell(61652, 'ECG3', '20') + Cell(61652, 'ECG3', '12'));
        Observer.Expect('cells', 'ECG2.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 s c120/20 P20B/120n2;;ECG2.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 s c210/20 c220/20 P20B/220n2;;ECG3.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 c120/20 s c210/20 c220/20 P20B/220n2;;ECG3.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;ECG3.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;ECG3.0=10,A@~L8~ph10/0 qP10A/0;;ECG3.-=@~L4~pqP0/0;;ECG3.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECG3.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;ECG3.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 c210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data16_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RHP1', '22') + Cell(61652, 'RHP1', '2') + Cell(61652, 'RHP1', '1') + Cell(61652, 'RHP1', '0') + Cell(61652, 'RHP1', '-') + Cell(61652, 'RHP1', '02') + Cell(61652, 'RHP1', '20') + Cell(61652, 'RHP1', '12') + Cell(61652, 'RHG1', '22') + Cell(61652, 'RHG1', '2'));
        Observer.Expect('cells', 'RHP1.22=10,A$20,B@110,n1$120,n2$210,n1$220,n2~L40~s ph10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;RHP1.2=10,A@110,n1$120,n2~L21~s ph10/0 qc110/10 c120/10 P10A/120n2;;RHP1.1=10,A@110,n1~L14~s ph10/0 qc110/10 P10A/110n1;;RHP1.0=10,A@~L8~s ph10/0 qP10A/0;;RHP1.-=@~L4~s pqP0/0;;RHP1.02=10,A$20,B@210,n1$220,n2~L26~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHP1.20=10,A$20,B@110,n1$120,n2~L26~s ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;RHP1.12=10,A$20,B@110,n1$210,n1$220,n2~L33~s ph10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;RHG1.22=10,A$20,B@110,n1$120,n2$210,n1$220,n2~L40~ps h10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;RHG1.2=10,A@110,n1$120,n2~L21~ps h10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data17_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RHG1', '1') + Cell(61652, 'RHG1', '0') + Cell(61652, 'RHG1', '-') + Cell(61652, 'RHG1', '02') + Cell(61652, 'RHG1', '20') + Cell(61652, 'RHG1', '12') + Cell(61652, 'RHG2', '22') + Cell(61652, 'RHG2', '2') + Cell(61652, 'RHG2', '1') + Cell(61652, 'RHG2', '0'));
        Observer.Expect('cells', 'RHG1.1=10,A@110,n1~L14~ps h10/0 qc110/10 P10A/110n1;;RHG1.0=10,A@~L8~ps h10/0 qP10A/0;;RHG1.-=@~L4~pqP0/0;;RHG1.02=10,A$20,B@210,n1$220,n2~L26~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG1.20=10,A$20,B@110,n1$120,n2~L26~ps h10/0 h20/0 qc110/20 c120/20 P20B/120n2;;RHG1.12=10,A$20,B@110,n1$210,n1$220,n2~L33~ps h10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;RHG2.22=10,A!20,B@110,n1$120,n2$210,n1$220,n2~L40~ph10/0 s h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;RHG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;RHG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RHG2.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data18_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RHG2', '-') + Cell(61652, 'RHG2', '02') + Cell(61652, 'RHG2', '20') + Cell(61652, 'RHG2', '12') + Cell(61652, 'RHF1', '22') + Cell(61652, 'RHF1', '2') + Cell(61652, 'RHF1', '1') + Cell(61652, 'RHF1', '0') + Cell(61652, 'RHF1', '-') + Cell(61652, 'RHF1', '02'));
        Observer.Expect('cells', 'RHG2.-=@~L4~pqP0/0;;RHG2.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHG2.20=10,A!20,B@110,n1$120,n2~L26~ph10/0 s h20/0 qc110/20 c120/20 P20B/120n2;;RHG2.12=10,A!20,B@110,n1$210,n1$220,n2~L33~ph10/0 s h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;RHF1.22=10,A$20,B@110,n1$120,n2$210,n1$220,n2~L40~ph10/0 s h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;RHF1.2=10,A@110,n1$120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;RHF1.1=10,A@110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;RHF1.0=10,A@~L8~ph10/0 s qP10A/0;;RHF1.-=@~L4~pqP0/0;;RHF1.02=10,A$20,B@210,n1$220,n2~L26~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data19_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RHF1', '20') + Cell(61652, 'RHF1', '12') + Cell(61652, 'RHF2', '22') + Cell(61652, 'RHF2', '2') + Cell(61652, 'RHF2', '1') + Cell(61652, 'RHF2', '0') + Cell(61652, 'RHF2', '-') + Cell(61652, 'RHF2', '02') + Cell(61652, 'RHF2', '20') + Cell(61652, 'RHF2', '12'));
        Observer.Expect('cells', 'RHF1.20=10,A$20,B@110,n1$120,n2~L26~ph10/0 s h20/0 qc110/20 c120/20 P20B/120n2;;RHF1.12=10,A$20,B@110,n1$210,n1$220,n2~L33~ph10/0 s h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;RHF2.22=10,A!20,B@110,n1$120,n2$210,n1$220,n2~L40~ph10/0 h20/0 s qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;RHF2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;RHF2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RHF2.0=10,A@~L8~ph10/0 qP10A/0;;RHF2.-=@~L4~pqP0/0;;RHF2.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RHF2.20=10,A!20,B@110,n1$120,n2~L26~ph10/0 h20/0 s qc110/20 c120/20 P20B/120n2;;RHF2.12=10,A!20,B@110,n1$210,n1$220,n2~L33~ph10/0 h20/0 s qc110/20 c210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data20_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RCP1', '22') + Cell(61652, 'RCP1', '2') + Cell(61652, 'RCP1', '1') + Cell(61652, 'RCP1', '0') + Cell(61652, 'RCP1', '-') + Cell(61652, 'RCP1', '02') + Cell(61652, 'RCP1', '20') + Cell(61652, 'RCP1', '12') + Cell(61652, 'RCP2', '22') + Cell(61652, 'RCP2', '2'));
        Observer.Expect('cells', 'RCP1.22=10,A!20,B@110,n1$120,n2$210,n1$220,n2~L40~ph10/0 h20/0 s qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;RCP1.2=10,A@110,n1$120,n2~L21~ph10/0 s qc110/10 c120/10 P10A/120n2;;RCP1.1=10,A@110,n1~L14~ph10/0 s qc110/10 P10A/110n1;;RCP1.0=10,A@~L8~ph10/0 s qP10A/0;;RCP1.-=@~L4~ps qP0/0;;RCP1.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RCP1.20=10,A!20,B@110,n1$120,n2~L26~ph10/0 h20/0 s qc110/20 c120/20 P20B/120n2;;RCP1.12=10,A!20,B@110,n1$210,n1$220,n2~L33~ph10/0 h20/0 s qc110/20 c210/20 c220/20 P20B/220n2;;RCP2.22=10,A!20,B@110,n1!120,n2!210,n1!220,n2~L40~ph10/0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;RCP2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data21_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RCP2', '1') + Cell(61652, 'RCP2', '0') + Cell(61652, 'RCP2', '-') + Cell(61652, 'RCP2', '02') + Cell(61652, 'RCP2', '20') + Cell(61652, 'RCP2', '12') + Cell(61652, 'RCG1', '22') + Cell(61652, 'RCG1', '2') + Cell(61652, 'RCG1', '1') + Cell(61652, 'RCG1', '0'));
        Observer.Expect('cells', 'RCP2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RCP2.0=10,A@~L8~ph10/0 qP10A/0;;RCP2.-=@~L4~pqP0/0;;RCP2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCP2.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;RCP2.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 c210/20 c220/20 P20B/220n2;;RCG1.22=10,A!20,B@110,n1$120,n2$210,n1$220,n2~L40~ph10/0 h20/0 qs c110/20 c120/20 c210/20 c220/20 P20B/220n2;;RCG1.2=10,A@110,n1$120,n2~L21~ph10/0 qs c110/10 c120/10 P10A/120n2;;RCG1.1=10,A@110,n1~L14~ph10/0 qs c110/10 P10A/110n1;;RCG1.0=10,A@~L8~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data22_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RCG1', '-') + Cell(61652, 'RCG1', '02') + Cell(61652, 'RCG1', '20') + Cell(61652, 'RCG1', '12') + Cell(61652, 'RCG2', '22') + Cell(61652, 'RCG2', '2') + Cell(61652, 'RCG2', '1') + Cell(61652, 'RCG2', '0') + Cell(61652, 'RCG2', '-') + Cell(61652, 'RCG2', '02'));
        Observer.Expect('cells', 'RCG1.-=@~L4~pqP0/0;;RCG1.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;RCG1.20=10,A!20,B@110,n1$120,n2~L26~ph10/0 h20/0 qs c110/20 c120/20 P20B/120n2;;RCG1.12=10,A!20,B@110,n1$210,n1$220,n2~L33~ph10/0 h20/0 qs c110/20 c210/20 c220/20 P20B/220n2;;RCG2.22=10,A!20,B@110,n1!120,n2$210,n1$220,n2~L40~ph10/0 h20/0 qc110/20 s c120/20 c210/20 c220/20 P20B/220n2;;RCG2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;RCG2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RCG2.0=10,A@~L8~ph10/0 qP10A/0;;RCG2.-=@~L4~pqP0/0;;RCG2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data23_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RCG2', '20') + Cell(61652, 'RCG2', '12') + Cell(61652, 'RCG3', '22') + Cell(61652, 'RCG3', '2') + Cell(61652, 'RCG3', '1') + Cell(61652, 'RCG3', '0') + Cell(61652, 'RCG3', '-') + Cell(61652, 'RCG3', '02') + Cell(61652, 'RCG3', '20') + Cell(61652, 'RCG3', '12'));
        Observer.Expect('cells', 'RCG2.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 s c120/20 P20B/120n2;;RCG2.12=10,A!20,B@110,n1!210,n1$220,n2~L33~ph10/0 h20/0 qc110/20 s c210/20 c220/20 P20B/220n2;;RCG3.22=10,A!20,B@110,n1!120,n2!210,n1$220,n2~L40~ph10/0 h20/0 qc110/20 c120/20 s c210/20 c220/20 P20B/220n2;;RCG3.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;RCG3.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RCG3.0=10,A@~L8~ph10/0 qP10A/0;;RCG3.-=@~L4~pqP0/0;;RCG3.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCG3.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 c120/20 P20B/120n2;;RCG3.12=10,A!20,B@110,n1!210,n1!220,n2~L33~ph10/0 h20/0 qc110/20 c210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data24_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RCF1', '22') + Cell(61652, 'RCF1', '2') + Cell(61652, 'RCF1', '1') + Cell(61652, 'RCF1', '0') + Cell(61652, 'RCF1', '-') + Cell(61652, 'RCF1', '02') + Cell(61652, 'RCF1', '20') + Cell(61652, 'RCF1', '12') + Cell(61652, 'RCF2', '22') + Cell(61652, 'RCF2', '2'));
        Observer.Expect('cells', 'RCF1.22=10,A!20,B@110,n1$120,n2$210,n1$220,n2~L40~ph10/0 h20/0 qc110/20 s c120/20 c210/20 c220/20 P20B/220n2;;RCF1.2=10,A@110,n1$120,n2~L21~ph10/0 qc110/10 s c120/10 P10A/120n2;;RCF1.1=10,A@110,n1~L14~ph10/0 qc110/10 s P10A/110n1;;RCF1.0=10,A@~L8~ph10/0 qP10A/0;;RCF1.-=@~L4~pqP0/0;;RCF1.02=10,A!20,B@210,n1$220,n2~L26~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCF1.20=10,A!20,B@110,n1$120,n2~L26~ph10/0 h20/0 qc110/20 s c120/20 P20B/120n2;;RCF1.12=10,A!20,B@110,n1$210,n1$220,n2~L33~ph10/0 h20/0 qc110/20 s c210/20 c220/20 P20B/220n2;;RCF2.22=10,A!20,B@110,n1!120,n2$210,n1$220,n2~L40~ph10/0 h20/0 qc110/20 c120/20 s c210/20 c220/20 P20B/220n2;;RCF2.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 s P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SNVF_UZUZ_Data25_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61652, 'RCF2', '1') + Cell(61652, 'RCF2', '0') + Cell(61652, 'RCF2', '-') + Cell(61652, 'RCF2', '02') + Cell(61652, 'RCF2', '20') + Cell(61652, 'RCF2', '12'));
        Observer.Expect('cells', 'RCF2.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;RCF2.0=10,A@~L8~ph10/0 qP10A/0;;RCF2.-=@~L4~pqP0/0;;RCF2.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;RCF2.20=10,A!20,B@110,n1!120,n2~L26~ph10/0 h20/0 qc110/20 c120/20 s P20B/120n2;;RCF2.12=10,A!20,B@110,n1!210,n1$220,n2~L33~ph10/0 h20/0 qc110/20 c210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'THP1', '22') + Cell(61653, 'THP1', '2') + Cell(61653, 'THP1', '1') + Cell(61653, 'THP1', '0') + Cell(61653, 'THP1', '-') + Cell(61653, 'THP1', '02') + Cell(61653, 'THP1', '20') + Cell(61653, 'THP1', '12') + Cell(61653, 'THG1', '22') + Cell(61653, 'THG1', '2'));
        Observer.Expect('cells', 'THP1.22=10   A   !20   B   $210  n1  !220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THP1.2=10   A   $110  n1  !120  n2  ~L32~s ph10/0 qc110/10 c120/10 P10A/120n2;;THP1.1=10   A   $110  n1  ~L22~s ph10/0 qc110/10 P10A/110n1;;THP1.0=10   A   $~L13~s ph10/0 qP10A/0;;THP1.-=$~L4~s pqP0/0;;THP1.02=10   A   !20   B   $210  n1  !220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THP1.20=10   A   !20   B   $~L23~s ph10/0 h20/0 qP20B/0;;THP1.12=10   A   !20   B   $210  n1  !220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG1.22=10   A   !20   B   $210  n1  !220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG1.2=10   A   $110  n1  !120  n2  ~L32~ps h10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'THG1', '1') + Cell(61653, 'THG1', '0') + Cell(61653, 'THG1', '-') + Cell(61653, 'THG1', '02') + Cell(61653, 'THG1', '20') + Cell(61653, 'THG1', '12') + Cell(61653, 'THG2', '22') + Cell(61653, 'THG2', '2') + Cell(61653, 'THG2', '1') + Cell(61653, 'THG2', '0'));
        Observer.Expect('cells', 'THG1.1=10   A   $110  n1  ~L22~ps h10/0 qc110/10 P10A/110n1;;THG1.0=10   A   $~L13~ps h10/0 qP10A/0;;THG1.-=@~L4~pqP0/0;;THG1.02=10   A   !20   B   $210  n1  !220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG1.20=10   A   !20   B   $~L23~ps h10/0 h20/0 qP20B/0;;THG1.12=10   A   !20   B   $210  n1  !220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;THG2.22=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THG2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;THG2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;THG2.0=10   A   @~L13~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'THG2', '-') + Cell(61653, 'THG2', '02') + Cell(61653, 'THG2', '20') + Cell(61653, 'THG2', '12') + Cell(61653, 'THF1', '22') + Cell(61653, 'THF1', '2') + Cell(61653, 'THF1', '1') + Cell(61653, 'THF1', '0') + Cell(61653, 'THF1', '-') + Cell(61653, 'THF1', '02'));
        Observer.Expect('cells', 'THG2.-=@~L4~pqP0/0;;THG2.02=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THG2.20=10   A   !20   B   $~L23~ph10/0 s h20/0 qP20B/0;;THG2.12=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THF1.22=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THF1.2=10   A   $110  n1  !120  n2  ~L32~ph10/0 s qc110/10 c120/10 P10A/120n2;;THF1.1=10   A   $110  n1  ~L22~ph10/0 s qc110/10 P10A/110n1;;THF1.0=10   A   $~L13~ph10/0 s qP10A/0;;THF1.-=@~L4~pqP0/0;;THF1.02=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'THF1', '20') + Cell(61653, 'THF1', '12') + Cell(61653, 'THF2', '22') + Cell(61653, 'THF2', '2') + Cell(61653, 'THF2', '1') + Cell(61653, 'THF2', '0') + Cell(61653, 'THF2', '-') + Cell(61653, 'THF2', '02') + Cell(61653, 'THF2', '20') + Cell(61653, 'THF2', '12'));
        Observer.Expect('cells', 'THF1.20=10   A   !20   B   $~L23~ph10/0 s h20/0 qP20B/0;;THF1.12=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;THF2.22=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;THF2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;THF2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;THF2.0=10   A   @~L13~ph10/0 qP10A/0;;THF2.-=@~L4~pqP0/0;;THF2.02=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;THF2.20=10   A   !20   B   $~L23~ph10/0 h20/0 s qP20B/0;;THF2.12=10   A   !20   B   $210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'TCP1', '22') + Cell(61653, 'TCP1', '2') + Cell(61653, 'TCP1', '1') + Cell(61653, 'TCP1', '0') + Cell(61653, 'TCP1', '-') + Cell(61653, 'TCP1', '02') + Cell(61653, 'TCP1', '20') + Cell(61653, 'TCP1', '12') + Cell(61653, 'TCP2', '22') + Cell(61653, 'TCP2', '2'));
        Observer.Expect('cells', 'TCP1.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;TCP1.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 s qc110/10 c120/10 P10A/120n2;;TCP1.1=10   A   @110  n1  ~L22~ph10/0 s qc110/10 P10A/110n1;;TCP1.0=10   A   @~L13~ph10/0 s qP10A/0;;TCP1.-=@~L4~ps qP0/0;;TCP1.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;TCP1.20=10   A   !20   B   @~L23~ph10/0 h20/0 s qP20B/0;;TCP1.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;TCP2.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCP2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'TCP2', '1') + Cell(61653, 'TCP2', '0') + Cell(61653, 'TCP2', '-') + Cell(61653, 'TCP2', '02') + Cell(61653, 'TCP2', '20') + Cell(61653, 'TCP2', '12') + Cell(61653, 'TCG1', '22') + Cell(61653, 'TCG1', '2') + Cell(61653, 'TCG1', '1') + Cell(61653, 'TCG1', '0'));
        Observer.Expect('cells', 'TCP2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;TCP2.0=10   A   @~L13~ph10/0 qP10A/0;;TCP2.-=@~L4~pqP0/0;;TCP2.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCP2.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;TCP2.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCG1.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;TCG1.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qs c110/10 c120/10 P10A/120n2;;TCG1.1=10   A   @110  n1  ~L22~ph10/0 qs c110/10 P10A/110n1;;TCG1.0=10   A   @~L13~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'TCG1', '-') + Cell(61653, 'TCG1', '02') + Cell(61653, 'TCG1', '20') + Cell(61653, 'TCG1', '12') + Cell(61653, 'TCG2', '22') + Cell(61653, 'TCG2', '2') + Cell(61653, 'TCG2', '1') + Cell(61653, 'TCG2', '0') + Cell(61653, 'TCG2', '-') + Cell(61653, 'TCG2', '02'));
        Observer.Expect('cells', 'TCG1.-=@~L4~pqP0/0;;TCG1.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;TCG1.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;TCG1.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;TCG2.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCG2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 s c120/10 P10A/120n2;;TCG2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;TCG2.0=10   A   @~L13~ph10/0 qP10A/0;;TCG2.-=@~L4~pqP0/0;;TCG2.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'TCG2', '20') + Cell(61653, 'TCG2', '12') + Cell(61653, 'TCG3', '22') + Cell(61653, 'TCG3', '2') + Cell(61653, 'TCG3', '1') + Cell(61653, 'TCG3', '0') + Cell(61653, 'TCG3', '-') + Cell(61653, 'TCG3', '02') + Cell(61653, 'TCG3', '20') + Cell(61653, 'TCG3', '12'));
        Observer.Expect('cells', 'TCG2.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;TCG2.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCG3.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCG3.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;TCG3.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;TCG3.0=10   A   @~L13~ph10/0 qP10A/0;;TCG3.-=@~L4~pqP0/0;;TCG3.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;TCG3.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;TCG3.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'TCF1', '22') + Cell(61653, 'TCF1', '2') + Cell(61653, 'TCF1', '1') + Cell(61653, 'TCF1', '0') + Cell(61653, 'TCF1', '-') + Cell(61653, 'TCF1', '02') + Cell(61653, 'TCF1', '20') + Cell(61653, 'TCF1', '12') + Cell(61653, 'TCF2', '22') + Cell(61653, 'TCF2', '2'));
        Observer.Expect('cells', 'TCF1.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCF1.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 s c120/10 P10A/120n2;;TCF1.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 s P10A/110n1;;TCF1.0=10   A   @~L13~ph10/0 qP10A/0;;TCF1.-=@~L4~pqP0/0;;TCF1.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCF1.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;TCF1.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;TCF2.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;TCF2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 s P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'TCF2', '1') + Cell(61653, 'TCF2', '0') + Cell(61653, 'TCF2', '-') + Cell(61653, 'TCF2', '02') + Cell(61653, 'TCF2', '20') + Cell(61653, 'TCF2', '12') + Cell(61653, 'EHP1', '22') + Cell(61653, 'EHP1', '2') + Cell(61653, 'EHP1', '1') + Cell(61653, 'EHP1', '0'));
        Observer.Expect('cells', 'TCF2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;TCF2.0=10   A   @~L13~ph10/0 qP10A/0;;TCF2.-=@~L4~pqP0/0;;TCF2.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;TCF2.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;TCF2.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;EHP1.22=10   A   !20   B   !210  n1  !220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHP1.2=10   A   !110  n1  !120  n2  ~L32~s ph10/0 qc110/10 c120/10 P10A/120n2;;EHP1.1=10   A   !110  n1  ~L22~s ph10/0 qc110/10 P10A/110n1;;EHP1.0=10   A   ~L12~s ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'EHP1', '-') + Cell(61653, 'EHP1', '02') + Cell(61653, 'EHP1', '20') + Cell(61653, 'EHP1', '12') + Cell(61653, 'EHG1', '22') + Cell(61653, 'EHG1', '2') + Cell(61653, 'EHG1', '1') + Cell(61653, 'EHG1', '0') + Cell(61653, 'EHG1', '-') + Cell(61653, 'EHG1', '02'));
        Observer.Expect('cells', 'EHP1.-=~L3~s pqP0/0;;EHP1.02=10   A   !20   B   !210  n1  !220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHP1.20=10   A   !20   B   ~L22~s ph10/0 h20/0 qP20B/0;;EHP1.12=10   A   !20   B   !210  n1  !220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHG1.22=10   A   !20   B   !210  n1  !220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHG1.2=10   A   !110  n1  !120  n2  ~L32~ps h10/0 qc110/10 c120/10 P10A/120n2;;EHG1.1=10   A   !110  n1  ~L22~ps h10/0 qc110/10 P10A/110n1;;EHG1.0=10   A   ~L12~ps h10/0 qP10A/0;;EHG1.-=@~L4~pqP0/0;;EHG1.02=10   A   !20   B   !210  n1  !220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data11_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'EHG1', '20') + Cell(61653, 'EHG1', '12') + Cell(61653, 'EHG2', '22') + Cell(61653, 'EHG2', '2') + Cell(61653, 'EHG2', '1') + Cell(61653, 'EHG2', '0') + Cell(61653, 'EHG2', '-') + Cell(61653, 'EHG2', '02') + Cell(61653, 'EHG2', '20') + Cell(61653, 'EHG2', '12'));
        Observer.Expect('cells', 'EHG1.20=10   A   !20   B   ~L22~ps h10/0 h20/0 qP20B/0;;EHG1.12=10   A   !20   B   !210  n1  !220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;EHG2.22=10   A   !20   B   !210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;EHG2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;EHG2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;EHG2.0=10   A   @~L13~ph10/0 qP10A/0;;EHG2.-=@~L4~pqP0/0;;EHG2.02=10   A   !20   B   !210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;EHG2.20=10   A   !20   B   ~L22~ph10/0 s h20/0 qP20B/0;;EHG2.12=10   A   !20   B   !210  n1  !220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data12_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'ECP1', '22') + Cell(61653, 'ECP1', '2') + Cell(61653, 'ECP1', '1') + Cell(61653, 'ECP1', '0') + Cell(61653, 'ECP1', '-') + Cell(61653, 'ECP1', '02') + Cell(61653, 'ECP1', '20') + Cell(61653, 'ECP1', '12') + Cell(61653, 'ECP2', '22') + Cell(61653, 'ECP2', '2'));
        Observer.Expect('cells', 'ECP1.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;ECP1.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 s qc110/10 c120/10 P10A/120n2;;ECP1.1=10   A   @110  n1  ~L22~ph10/0 s qc110/10 P10A/110n1;;ECP1.0=10   A   @~L13~ph10/0 s qP10A/0;;ECP1.-=@~L4~ps qP0/0;;ECP1.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;ECP1.20=10   A   !20   B   @~L23~ph10/0 h20/0 s qP20B/0;;ECP1.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;ECP2.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECP2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data13_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'ECP2', '1') + Cell(61653, 'ECP2', '0') + Cell(61653, 'ECP2', '-') + Cell(61653, 'ECP2', '02') + Cell(61653, 'ECP2', '20') + Cell(61653, 'ECP2', '12') + Cell(61653, 'ECG1', '22') + Cell(61653, 'ECG1', '2') + Cell(61653, 'ECG1', '1') + Cell(61653, 'ECG1', '0'));
        Observer.Expect('cells', 'ECP2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;ECP2.0=10   A   @~L13~ph10/0 qP10A/0;;ECP2.-=@~L4~pqP0/0;;ECP2.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECP2.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;ECP2.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECG1.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;ECG1.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qs c110/10 c120/10 P10A/120n2;;ECG1.1=10   A   @110  n1  ~L22~ph10/0 qs c110/10 P10A/110n1;;ECG1.0=10   A   @~L13~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data14_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'ECG1', '-') + Cell(61653, 'ECG1', '02') + Cell(61653, 'ECG1', '20') + Cell(61653, 'ECG1', '12') + Cell(61653, 'ECG2', '22') + Cell(61653, 'ECG2', '2') + Cell(61653, 'ECG2', '1') + Cell(61653, 'ECG2', '0') + Cell(61653, 'ECG2', '-') + Cell(61653, 'ECG2', '02'));
        Observer.Expect('cells', 'ECG1.-=@~L4~pqP0/0;;ECG1.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;ECG1.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;ECG1.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;ECG2.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;ECG2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 s c120/10 P10A/120n2;;ECG2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;ECG2.0=10   A   @~L13~ph10/0 qP10A/0;;ECG2.-=@~L4~pqP0/0;;ECG2.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data15_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'ECG2', '20') + Cell(61653, 'ECG2', '12') + Cell(61653, 'ECG3', '22') + Cell(61653, 'ECG3', '2') + Cell(61653, 'ECG3', '1') + Cell(61653, 'ECG3', '0') + Cell(61653, 'ECG3', '-') + Cell(61653, 'ECG3', '02') + Cell(61653, 'ECG3', '20') + Cell(61653, 'ECG3', '12'));
        Observer.Expect('cells', 'ECG2.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;ECG2.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;ECG3.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECG3.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;ECG3.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;ECG3.0=10   A   @~L13~ph10/0 qP10A/0;;ECG3.-=@~L4~pqP0/0;;ECG3.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;ECG3.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;ECG3.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data16_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RHP1', '22') + Cell(61653, 'RHP1', '2') + Cell(61653, 'RHP1', '1') + Cell(61653, 'RHP1', '0') + Cell(61653, 'RHP1', '-') + Cell(61653, 'RHP1', '02') + Cell(61653, 'RHP1', '20') + Cell(61653, 'RHP1', '12') + Cell(61653, 'RHG1', '22') + Cell(61653, 'RHG1', '2'));
        Observer.Expect('cells', 'RHP1.22=10   A   $20   B   @210  n1  $220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHP1.2=10   A   @110  n1  $120  n2  ~L32~s ph10/0 qc110/10 c120/10 P10A/120n2;;RHP1.1=10   A   @110  n1  ~L22~s ph10/0 qc110/10 P10A/110n1;;RHP1.0=10   A   @~L13~s ph10/0 qP10A/0;;RHP1.-=@~L4~s pqP0/0;;RHP1.02=10   A   $20   B   @210  n1  $220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHP1.20=10   A   $20   B   @~L23~s ph10/0 h20/0 qP20B/0;;RHP1.12=10   A   $20   B   @210  n1  $220  n2  ~L42~s ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG1.22=10   A   $20   B   @210  n1  $220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG1.2=10   A   @110  n1  $120  n2  ~L32~ps h10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data17_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RHG1', '1') + Cell(61653, 'RHG1', '0') + Cell(61653, 'RHG1', '-') + Cell(61653, 'RHG1', '02') + Cell(61653, 'RHG1', '20') + Cell(61653, 'RHG1', '12') + Cell(61653, 'RHG2', '22') + Cell(61653, 'RHG2', '2') + Cell(61653, 'RHG2', '1') + Cell(61653, 'RHG2', '0'));
        Observer.Expect('cells', 'RHG1.1=10   A   @110  n1  ~L22~ps h10/0 qc110/10 P10A/110n1;;RHG1.0=10   A   @~L13~ps h10/0 qP10A/0;;RHG1.-=@~L4~pqP0/0;;RHG1.02=10   A   $20   B   @210  n1  $220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG1.20=10   A   $20   B   @~L23~ps h10/0 h20/0 qP20B/0;;RHG1.12=10   A   $20   B   @210  n1  $220  n2  ~L42~ps h10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RHG2.22=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHG2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;RHG2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;RHG2.0=10   A   @~L13~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data18_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RHG2', '-') + Cell(61653, 'RHG2', '02') + Cell(61653, 'RHG2', '20') + Cell(61653, 'RHG2', '12') + Cell(61653, 'RHF1', '22') + Cell(61653, 'RHF1', '2') + Cell(61653, 'RHF1', '1') + Cell(61653, 'RHF1', '0') + Cell(61653, 'RHF1', '-') + Cell(61653, 'RHF1', '02'));
        Observer.Expect('cells', 'RHG2.-=@~L4~pqP0/0;;RHG2.02=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHG2.20=10   A   !20   B   @~L23~ph10/0 s h20/0 qP20B/0;;RHG2.12=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHF1.22=10   A   $20   B   @210  n1  $220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHF1.2=10   A   @110  n1  $120  n2  ~L32~ph10/0 s qc110/10 c120/10 P10A/120n2;;RHF1.1=10   A   @110  n1  ~L22~ph10/0 s qc110/10 P10A/110n1;;RHF1.0=10   A   @~L13~ph10/0 s qP10A/0;;RHF1.-=@~L4~pqP0/0;;RHF1.02=10   A   $20   B   @210  n1  $220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data19_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RHF1', '20') + Cell(61653, 'RHF1', '12') + Cell(61653, 'RHF2', '22') + Cell(61653, 'RHF2', '2') + Cell(61653, 'RHF2', '1') + Cell(61653, 'RHF2', '0') + Cell(61653, 'RHF2', '-') + Cell(61653, 'RHF2', '02') + Cell(61653, 'RHF2', '20') + Cell(61653, 'RHF2', '12'));
        Observer.Expect('cells', 'RHF1.20=10   A   $20   B   @~L23~ph10/0 s h20/0 qP20B/0;;RHF1.12=10   A   $20   B   @210  n1  $220  n2  ~L42~ph10/0 s h20/0 qc210/20 c220/20 P20B/220n2;;RHF2.22=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RHF2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;RHF2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;RHF2.0=10   A   @~L13~ph10/0 qP10A/0;;RHF2.-=@~L4~pqP0/0;;RHF2.02=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RHF2.20=10   A   !20   B   @~L23~ph10/0 h20/0 s qP20B/0;;RHF2.12=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data20_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RCP1', '22') + Cell(61653, 'RCP1', '2') + Cell(61653, 'RCP1', '1') + Cell(61653, 'RCP1', '0') + Cell(61653, 'RCP1', '-') + Cell(61653, 'RCP1', '02') + Cell(61653, 'RCP1', '20') + Cell(61653, 'RCP1', '12') + Cell(61653, 'RCP2', '22') + Cell(61653, 'RCP2', '2'));
        Observer.Expect('cells', 'RCP1.22=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RCP1.2=10   A   @110  n1  $120  n2  ~L32~ph10/0 s qc110/10 c120/10 P10A/120n2;;RCP1.1=10   A   @110  n1  ~L22~ph10/0 s qc110/10 P10A/110n1;;RCP1.0=10   A   @~L13~ph10/0 s qP10A/0;;RCP1.-=@~L4~ps qP0/0;;RCP1.02=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RCP1.20=10   A   !20   B   @~L23~ph10/0 h20/0 s qP20B/0;;RCP1.12=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 s qc210/20 c220/20 P20B/220n2;;RCP2.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCP2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data21_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RCP2', '1') + Cell(61653, 'RCP2', '0') + Cell(61653, 'RCP2', '-') + Cell(61653, 'RCP2', '02') + Cell(61653, 'RCP2', '20') + Cell(61653, 'RCP2', '12') + Cell(61653, 'RCG1', '22') + Cell(61653, 'RCG1', '2') + Cell(61653, 'RCG1', '1') + Cell(61653, 'RCG1', '0'));
        Observer.Expect('cells', 'RCP2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;RCP2.0=10   A   @~L13~ph10/0 qP10A/0;;RCP2.-=@~L4~pqP0/0;;RCP2.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCP2.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;RCP2.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCG1.22=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;RCG1.2=10   A   @110  n1  $120  n2  ~L32~ph10/0 qs c110/10 c120/10 P10A/120n2;;RCG1.1=10   A   @110  n1  ~L22~ph10/0 qs c110/10 P10A/110n1;;RCG1.0=10   A   @~L13~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data22_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RCG1', '-') + Cell(61653, 'RCG1', '02') + Cell(61653, 'RCG1', '20') + Cell(61653, 'RCG1', '12') + Cell(61653, 'RCG2', '22') + Cell(61653, 'RCG2', '2') + Cell(61653, 'RCG2', '1') + Cell(61653, 'RCG2', '0') + Cell(61653, 'RCG2', '-') + Cell(61653, 'RCG2', '02'));
        Observer.Expect('cells', 'RCG1.-=@~L4~pqP0/0;;RCG1.02=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;RCG1.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;RCG1.12=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 qs c210/20 c220/20 P20B/220n2;;RCG2.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCG2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 s c120/10 P10A/120n2;;RCG2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;RCG2.0=10   A   @~L13~ph10/0 qP10A/0;;RCG2.-=@~L4~pqP0/0;;RCG2.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data23_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RCG2', '20') + Cell(61653, 'RCG2', '12') + Cell(61653, 'RCG3', '22') + Cell(61653, 'RCG3', '2') + Cell(61653, 'RCG3', '1') + Cell(61653, 'RCG3', '0') + Cell(61653, 'RCG3', '-') + Cell(61653, 'RCG3', '02') + Cell(61653, 'RCG3', '20') + Cell(61653, 'RCG3', '12'));
        Observer.Expect('cells', 'RCG2.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;RCG2.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCG3.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCG3.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;RCG3.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;RCG3.0=10   A   @~L13~ph10/0 qP10A/0;;RCG3.-=@~L4~pqP0/0;;RCG3.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;RCG3.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;RCG3.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data24_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RCF1', '22') + Cell(61653, 'RCF1', '2') + Cell(61653, 'RCF1', '1') + Cell(61653, 'RCF1', '0') + Cell(61653, 'RCF1', '-') + Cell(61653, 'RCF1', '02') + Cell(61653, 'RCF1', '20') + Cell(61653, 'RCF1', '12') + Cell(61653, 'RCF2', '22') + Cell(61653, 'RCF2', '2'));
        Observer.Expect('cells', 'RCF1.22=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCF1.2=10   A   @110  n1  $120  n2  ~L32~ph10/0 qc110/10 s c120/10 P10A/120n2;;RCF1.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 s P10A/110n1;;RCF1.0=10   A   @~L13~ph10/0 qP10A/0;;RCF1.-=@~L4~pqP0/0;;RCF1.02=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCF1.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;RCF1.12=10   A   !20   B   @210  n1  $220  n2  ~L42~ph10/0 h20/0 qc210/20 s c220/20 P20B/220n2;;RCF2.22=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;RCF2.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 s P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_UZUZ_Data25_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61653, 'RCF2', '1') + Cell(61653, 'RCF2', '0') + Cell(61653, 'RCF2', '-') + Cell(61653, 'RCF2', '02') + Cell(61653, 'RCF2', '20') + Cell(61653, 'RCF2', '12'));
        Observer.Expect('cells', 'RCF2.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;RCF2.0=10   A   @~L13~ph10/0 qP10A/0;;RCF2.-=@~L4~pqP0/0;;RCF2.02=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;RCF2.20=10   A   !20   B   @~L23~ph10/0 h20/0 qP20B/0;;RCF2.12=10   A   !20   B   @210  n1  !220  n2  ~L42~ph10/0 h20/0 qc210/20 c220/20 s P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'THP1', '22') + Cell(61654, 'THP1', '2') + Cell(61654, 'THP1', '1') + Cell(61654, 'THP1', '0') + Cell(61654, 'THP1', '-') + Cell(61654, 'THP1', '02') + Cell(61654, 'THP1', '20') + Cell(61654, 'THP1', '12') + Cell(61654, 'THG1', '22') + Cell(61654, 'THG1', '2'));
        Observer.Expect('cells', 'THP1.22=10,A,110,n1!120,n2$!20,B,210,n1!220,n2$~L42~s ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;THP1.2=10,A,110,n1!120,n2$~L22~s ph10/0 qc110/10 c120/10 P10A/120n2;;THP1.1=10,A,110,n1$~L15~s ph10/0 qc110/10 P10A/110n1;;THP1.0=10,A,$~L9~s ph10/0 qP10A/0;;THP1.-=~L3~s pP0/0;;THP1.02=10,A,$!20,B,210,n1!220,n2$~L29~s ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;THP1.20=10,A,110,n1!120,n2$!20,B,$~L29~s ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;THP1.12=10,A,110,n1$!20,B,210,n1!220,n2$~L35~s ph10/0 qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;THG1.22=10,A,110,n1!120,n2$!20,B,210,n1!220,n2$~L42~ps h10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;THG1.2=10,A,110,n1!120,n2$~L22~ps h10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'THG1', '1') + Cell(61654, 'THG1', '0') + Cell(61654, 'THG1', '-') + Cell(61654, 'THG1', '02') + Cell(61654, 'THG1', '20') + Cell(61654, 'THG1', '12') + Cell(61654, 'THG2', '22') + Cell(61654, 'THG2', '2') + Cell(61654, 'THG2', '1') + Cell(61654, 'THG2', '0'));
        Observer.Expect('cells', 'THG1.1=10,A,110,n1$~L15~ps h10/0 qc110/10 P10A/110n1;;THG1.0=10,A,$~L9~ps h10/0 qP10A/0;;THG1.-=~L3~pP0/0;;THG1.02=10,A,$!20,B,210,n1!220,n2$~L29~ps h10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;THG1.20=10,A,110,n1!120,n2$!20,B,$~L29~ps h10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;THG1.12=10,A,110,n1$!20,B,210,n1!220,n2$~L35~ps h10/0 qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;THG2.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2$~L42~ph10/0 qc110/10 c120/10 s h20/120 qc210/20 c220/20 P20B/220n2;;THG2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;THG2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;THG2.0=10,A,@~L9~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'THG2', '-') + Cell(61654, 'THG2', '02') + Cell(61654, 'THG2', '20') + Cell(61654, 'THG2', '12') + Cell(61654, 'THF1', '22') + Cell(61654, 'THF1', '2') + Cell(61654, 'THF1', '1') + Cell(61654, 'THF1', '0') + Cell(61654, 'THF1', '-') + Cell(61654, 'THF1', '02'));
        Observer.Expect('cells', 'THG2.-=~L3~pP0/0;;THG2.02=10,A,@!20,B,210,n1!220,n2$~L29~ph10/0 qs h20/0 qc210/20 c220/20 P20B/220n2;;THG2.20=10,A,110,n1!120,n2@!20,B,$~L29~ph10/0 qc110/10 c120/10 s h20/120 qP20B/120n2;;THG2.12=10,A,110,n1@!20,B,210,n1!220,n2$~L35~ph10/0 qc110/10 s h20/110 qc210/20 c220/20 P20B/220n2;;THF1.22=10,A,110,n1!120,n2$!20,B,210,n1!220,n2$~L42~ph10/0 s qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;THF1.2=10,A,110,n1!120,n2$~L22~ph10/0 s qc110/10 c120/10 P10A/120n2;;THF1.1=10,A,110,n1$~L15~ph10/0 s qc110/10 P10A/110n1;;THF1.0=10,A,$~L9~ph10/0 s qP10A/0;;THF1.-=~L3~pP0/0;;THF1.02=10,A,$!20,B,210,n1!220,n2$~L29~ph10/0 s qh20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'THF1', '20') + Cell(61654, 'THF1', '12') + Cell(61654, 'THF2', '22') + Cell(61654, 'THF2', '2') + Cell(61654, 'THF2', '1') + Cell(61654, 'THF2', '0') + Cell(61654, 'THF2', '-') + Cell(61654, 'THF2', '02') + Cell(61654, 'THF2', '20') + Cell(61654, 'THF2', '12'));
        Observer.Expect('cells', 'THF1.20=10,A,110,n1!120,n2$!20,B,$~L29~ph10/0 s qc110/10 c120/10 h20/120 qP20B/120n2;;THF1.12=10,A,110,n1$!20,B,210,n1!220,n2$~L35~ph10/0 s qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;THF2.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2$~L42~ph10/0 qc110/10 c120/10 h20/120 s qc210/20 c220/20 P20B/220n2;;THF2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;THF2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;THF2.0=10,A,@~L9~ph10/0 qP10A/0;;THF2.-=~L3~pP0/0;;THF2.02=10,A,@!20,B,210,n1!220,n2$~L29~ph10/0 qh20/0 s qc210/20 c220/20 P20B/220n2;;THF2.20=10,A,110,n1!120,n2@!20,B,$~L29~ph10/0 qc110/10 c120/10 h20/120 s qP20B/120n2;;THF2.12=10,A,110,n1@!20,B,210,n1!220,n2$~L35~ph10/0 qc110/10 h20/110 s qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'TCP1', '22') + Cell(61654, 'TCP1', '2') + Cell(61654, 'TCP1', '1') + Cell(61654, 'TCP1', '0') + Cell(61654, 'TCP1', '-') + Cell(61654, 'TCP1', '02') + Cell(61654, 'TCP1', '20') + Cell(61654, 'TCP1', '12') + Cell(61654, 'TCP2', '22') + Cell(61654, 'TCP2', '2'));
        Observer.Expect('cells', 'TCP1.22=10,A,110,n1!120,n2$!20,B,210,n1!220,n2$~L42~ph10/0 s qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;TCP1.2=10,A,110,n1!120,n2$~L22~ph10/0 s qc110/10 c120/10 P10A/120n2;;TCP1.1=10,A,110,n1$~L15~ph10/0 s qc110/10 P10A/110n1;;TCP1.0=10,A,$~L9~ph10/0 s qP10A/0;;TCP1.-=~L3~pP0/0;;TCP1.02=10,A,$!20,B,210,n1!220,n2$~L29~ph10/0 s qh20/0 qc210/20 c220/20 P20B/220n2;;TCP1.20=10,A,110,n1!120,n2$!20,B,$~L29~ph10/0 s qc110/10 c120/10 h20/120 qP20B/120n2;;TCP1.12=10,A,110,n1$!20,B,210,n1!220,n2$~L35~ph10/0 s qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;TCP2.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2$~L42~ph10/0 qc110/10 c120/10 h20/120 s qc210/20 c220/20 P20B/220n2;;TCP2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'TCP2', '1') + Cell(61654, 'TCP2', '0') + Cell(61654, 'TCP2', '-') + Cell(61654, 'TCP2', '02') + Cell(61654, 'TCP2', '20') + Cell(61654, 'TCP2', '12') + Cell(61654, 'TCG1', '22') + Cell(61654, 'TCG1', '2') + Cell(61654, 'TCG1', '1') + Cell(61654, 'TCG1', '0'));
        Observer.Expect('cells', 'TCP2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;TCP2.0=10,A,@~L9~ph10/0 qP10A/0;;TCP2.-=~L3~pP0/0;;TCP2.02=10,A,@!20,B,210,n1!220,n2$~L29~ph10/0 qh20/0 s qc210/20 c220/20 P20B/220n2;;TCP2.20=10,A,110,n1!120,n2@!20,B,$~L29~ph10/0 qc110/10 c120/10 h20/120 s qP20B/120n2;;TCP2.12=10,A,110,n1@!20,B,210,n1!220,n2$~L35~ph10/0 qc110/10 h20/110 s qc210/20 c220/20 P20B/220n2;;TCG1.22=10,A,110,n1!120,n2$!20,B,210,n1!220,n2$~L42~ph10/0 qs c110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;TCG1.2=10,A,110,n1!120,n2$~L22~ph10/0 qs c110/10 c120/10 P10A/120n2;;TCG1.1=10,A,110,n1$~L15~ph10/0 qs c110/10 P10A/110n1;;TCG1.0=10,A,@~L9~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'TCG1', '-') + Cell(61654, 'TCG1', '02') + Cell(61654, 'TCG1', '20') + Cell(61654, 'TCG1', '12') + Cell(61654, 'TCG2', '22') + Cell(61654, 'TCG2', '2') + Cell(61654, 'TCG2', '1') + Cell(61654, 'TCG2', '0') + Cell(61654, 'TCG2', '-') + Cell(61654, 'TCG2', '02'));
        Observer.Expect('cells', 'TCG1.-=~L3~pP0/0;;TCG1.02=10,A,@!20,B,210,n1!220,n2$~L29~ph10/0 qh20/0 qs c210/20 c220/20 P20B/220n2;;TCG1.20=10,A,110,n1!120,n2$!20,B,$~L29~ph10/0 qs c110/10 c120/10 h20/120 qP20B/120n2;;TCG1.12=10,A,110,n1$!20,B,210,n1!220,n2$~L35~ph10/0 qs c110/10 h20/110 qc210/20 c220/20 P20B/220n2;;TCG2.22=10,A,110,n1!120,n2$!20,B,210,n1!220,n2$~L42~ph10/0 qc110/10 s c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;TCG2.2=10,A,110,n1!120,n2$~L22~ph10/0 qc110/10 s c120/10 P10A/120n2;;TCG2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;TCG2.0=10,A,@~L9~ph10/0 qP10A/0;;TCG2.-=~L3~pP0/0;;TCG2.02=10,A,@!20,B,210,n1!220,n2$~L29~ph10/0 qh20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'TCG2', '20') + Cell(61654, 'TCG2', '12') + Cell(61654, 'TCG3', '22') + Cell(61654, 'TCG3', '2') + Cell(61654, 'TCG3', '1') + Cell(61654, 'TCG3', '0') + Cell(61654, 'TCG3', '-') + Cell(61654, 'TCG3', '02') + Cell(61654, 'TCG3', '20') + Cell(61654, 'TCG3', '12'));
        Observer.Expect('cells', 'TCG2.20=10,A,110,n1!120,n2$!20,B,$~L29~ph10/0 qc110/10 s c120/10 h20/120 qP20B/120n2;;TCG2.12=10,A,110,n1@!20,B,210,n1!220,n2$~L35~ph10/0 qc110/10 h20/110 qs c210/20 c220/20 P20B/220n2;;TCG3.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2$~L42~ph10/0 qc110/10 c120/10 h20/120 qs c210/20 c220/20 P20B/220n2;;TCG3.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;TCG3.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;TCG3.0=10,A,@~L9~ph10/0 qP10A/0;;TCG3.-=~L3~pP0/0;;TCG3.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;TCG3.20=10,A,110,n1!120,n2@!20,B,@~L29~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;TCG3.12=10,A,110,n1@!20,B,210,n1!220,n2$~L35~ph10/0 qc110/10 h20/110 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'TCF1', '22') + Cell(61654, 'TCF1', '2') + Cell(61654, 'TCF1', '1') + Cell(61654, 'TCF1', '0') + Cell(61654, 'TCF1', '-') + Cell(61654, 'TCF1', '02') + Cell(61654, 'TCF1', '20') + Cell(61654, 'TCF1', '12') + Cell(61654, 'TCF2', '22') + Cell(61654, 'TCF2', '2'));
        Observer.Expect('cells', 'TCF1.22=10,A,110,n1!120,n2$!20,B,210,n1!220,n2$~L42~ph10/0 qc110/10 s c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;TCF1.2=10,A,110,n1!120,n2$~L22~ph10/0 qc110/10 s c120/10 P10A/120n2;;TCF1.1=10,A,110,n1$~L15~ph10/0 qc110/10 s P10A/110n1;;TCF1.0=10,A,@~L9~ph10/0 qP10A/0;;TCF1.-=~L3~pP0/0;;TCF1.02=10,A,@!20,B,210,n1!220,n2$~L29~ph10/0 qh20/0 qc210/20 s c220/20 P20B/220n2;;TCF1.20=10,A,110,n1!120,n2$!20,B,$~L29~ph10/0 qc110/10 s c120/10 h20/120 qP20B/120n2;;TCF1.12=10,A,110,n1$!20,B,210,n1!220,n2$~L35~ph10/0 qc110/10 s h20/110 qc210/20 c220/20 P20B/220n2;;TCF2.22=10,A,110,n1!120,n2$!20,B,210,n1!220,n2$~L42~ph10/0 qc110/10 c120/10 s h20/120 qc210/20 c220/20 P20B/220n2;;TCF2.2=10,A,110,n1!120,n2$~L22~ph10/0 qc110/10 c120/10 s P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'TCF2', '1') + Cell(61654, 'TCF2', '0') + Cell(61654, 'TCF2', '-') + Cell(61654, 'TCF2', '02') + Cell(61654, 'TCF2', '20') + Cell(61654, 'TCF2', '12') + Cell(61654, 'EHP1', '22') + Cell(61654, 'EHP1', '2') + Cell(61654, 'EHP1', '1') + Cell(61654, 'EHP1', '0'));
        Observer.Expect('cells', 'TCF2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;TCF2.0=10,A,@~L9~ph10/0 qP10A/0;;TCF2.-=~L3~pP0/0;;TCF2.02=10,A,@!20,B,210,n1!220,n2$~L29~ph10/0 qh20/0 qc210/20 c220/20 s P20B/220n2;;TCF2.20=10,A,110,n1!120,n2$!20,B,$~L29~ph10/0 qc110/10 c120/10 s h20/120 qP20B/120n2;;TCF2.12=10,A,110,n1@!20,B,210,n1!220,n2$~L35~ph10/0 qc110/10 h20/110 qc210/20 s c220/20 P20B/220n2;;EHP1.22=10,A,110,n1!120,n2!!20,B,210,n1!220,n2!~L42~s ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;EHP1.2=10,A,110,n1!120,n2!~L22~s ph10/0 qc110/10 c120/10 P10A/120n2;;EHP1.1=10,A,110,n1!~L15~s ph10/0 qc110/10 P10A/110n1;;EHP1.0=10,A,!~L9~s ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'EHP1', '-') + Cell(61654, 'EHP1', '02') + Cell(61654, 'EHP1', '20') + Cell(61654, 'EHP1', '12') + Cell(61654, 'EHG1', '22') + Cell(61654, 'EHG1', '2') + Cell(61654, 'EHG1', '1') + Cell(61654, 'EHG1', '0') + Cell(61654, 'EHG1', '-') + Cell(61654, 'EHG1', '02'));
        Observer.Expect('cells', 'EHP1.-=~L3~s pP0/0;;EHP1.02=10,A,!!20,B,210,n1!220,n2!~L29~s ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;EHP1.20=10,A,110,n1!120,n2!!20,B,!~L29~s ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;EHP1.12=10,A,110,n1!!20,B,210,n1!220,n2!~L35~s ph10/0 qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;EHG1.22=10,A,110,n1!120,n2!!20,B,210,n1!220,n2!~L42~ps h10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;EHG1.2=10,A,110,n1!120,n2!~L22~ps h10/0 qc110/10 c120/10 P10A/120n2;;EHG1.1=10,A,110,n1!~L15~ps h10/0 qc110/10 P10A/110n1;;EHG1.0=10,A,!~L9~ps h10/0 qP10A/0;;EHG1.-=~L3~pP0/0;;EHG1.02=10,A,!!20,B,210,n1!220,n2!~L29~ps h10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data11_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'EHG1', '20') + Cell(61654, 'EHG1', '12') + Cell(61654, 'EHG2', '22') + Cell(61654, 'EHG2', '2') + Cell(61654, 'EHG2', '1') + Cell(61654, 'EHG2', '0') + Cell(61654, 'EHG2', '-') + Cell(61654, 'EHG2', '02') + Cell(61654, 'EHG2', '20') + Cell(61654, 'EHG2', '12'));
        Observer.Expect('cells', 'EHG1.20=10,A,110,n1!120,n2!!20,B,!~L29~ps h10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;EHG1.12=10,A,110,n1!!20,B,210,n1!220,n2!~L35~ps h10/0 qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;EHG2.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2!~L42~ph10/0 qc110/10 c120/10 s h20/120 qc210/20 c220/20 P20B/220n2;;EHG2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;EHG2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;EHG2.0=10,A,@~L9~ph10/0 qP10A/0;;EHG2.-=~L3~pP0/0;;EHG2.02=10,A,@!20,B,210,n1!220,n2!~L29~ph10/0 qs h20/0 qc210/20 c220/20 P20B/220n2;;EHG2.20=10,A,110,n1!120,n2@!20,B,!~L29~ph10/0 qc110/10 c120/10 s h20/120 qP20B/120n2;;EHG2.12=10,A,110,n1@!20,B,210,n1!220,n2!~L35~ph10/0 qc110/10 s h20/110 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data12_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'ECP1', '22') + Cell(61654, 'ECP1', '2') + Cell(61654, 'ECP1', '1') + Cell(61654, 'ECP1', '0') + Cell(61654, 'ECP1', '-') + Cell(61654, 'ECP1', '02') + Cell(61654, 'ECP1', '20') + Cell(61654, 'ECP1', '12') + Cell(61654, 'ECP2', '22') + Cell(61654, 'ECP2', '2'));
        Observer.Expect('cells', 'ECP1.22=10,A,110,n1!120,n2!!20,B,210,n1!220,n2!~L42~ph10/0 s qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;ECP1.2=10,A,110,n1!120,n2!~L22~ph10/0 s qc110/10 c120/10 P10A/120n2;;ECP1.1=10,A,110,n1!~L15~ph10/0 s qc110/10 P10A/110n1;;ECP1.0=10,A,!~L9~ph10/0 s qP10A/0;;ECP1.-=~L3~pP0/0;;ECP1.02=10,A,!!20,B,210,n1!220,n2!~L29~ph10/0 s qh20/0 qc210/20 c220/20 P20B/220n2;;ECP1.20=10,A,110,n1!120,n2!!20,B,!~L29~ph10/0 s qc110/10 c120/10 h20/120 qP20B/120n2;;ECP1.12=10,A,110,n1!!20,B,210,n1!220,n2!~L35~ph10/0 s qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;ECP2.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2!~L42~ph10/0 qc110/10 c120/10 h20/120 s qc210/20 c220/20 P20B/220n2;;ECP2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data13_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'ECP2', '1') + Cell(61654, 'ECP2', '0') + Cell(61654, 'ECP2', '-') + Cell(61654, 'ECP2', '02') + Cell(61654, 'ECP2', '20') + Cell(61654, 'ECP2', '12') + Cell(61654, 'ECG1', '22') + Cell(61654, 'ECG1', '2') + Cell(61654, 'ECG1', '1') + Cell(61654, 'ECG1', '0'));
        Observer.Expect('cells', 'ECP2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;ECP2.0=10,A,@~L9~ph10/0 qP10A/0;;ECP2.-=~L3~pP0/0;;ECP2.02=10,A,@!20,B,210,n1!220,n2!~L29~ph10/0 qh20/0 s qc210/20 c220/20 P20B/220n2;;ECP2.20=10,A,110,n1!120,n2@!20,B,!~L29~ph10/0 qc110/10 c120/10 h20/120 s qP20B/120n2;;ECP2.12=10,A,110,n1@!20,B,210,n1!220,n2!~L35~ph10/0 qc110/10 h20/110 s qc210/20 c220/20 P20B/220n2;;ECG1.22=10,A,110,n1!120,n2!!20,B,210,n1!220,n2!~L42~ph10/0 qs c110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;ECG1.2=10,A,110,n1!120,n2!~L22~ph10/0 qs c110/10 c120/10 P10A/120n2;;ECG1.1=10,A,110,n1!~L15~ph10/0 qs c110/10 P10A/110n1;;ECG1.0=10,A,@~L9~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data14_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'ECG1', '-') + Cell(61654, 'ECG1', '02') + Cell(61654, 'ECG1', '20') + Cell(61654, 'ECG1', '12') + Cell(61654, 'ECG2', '22') + Cell(61654, 'ECG2', '2') + Cell(61654, 'ECG2', '1') + Cell(61654, 'ECG2', '0') + Cell(61654, 'ECG2', '-') + Cell(61654, 'ECG2', '02'));
        Observer.Expect('cells', 'ECG1.-=~L3~pP0/0;;ECG1.02=10,A,@!20,B,210,n1!220,n2!~L29~ph10/0 qh20/0 qs c210/20 c220/20 P20B/220n2;;ECG1.20=10,A,110,n1!120,n2!!20,B,!~L29~ph10/0 qs c110/10 c120/10 h20/120 qP20B/120n2;;ECG1.12=10,A,110,n1!!20,B,210,n1!220,n2!~L35~ph10/0 qs c110/10 h20/110 qc210/20 c220/20 P20B/220n2;;ECG2.22=10,A,110,n1!120,n2!!20,B,210,n1!220,n2!~L42~ph10/0 qc110/10 s c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;ECG2.2=10,A,110,n1!120,n2!~L22~ph10/0 qc110/10 s c120/10 P10A/120n2;;ECG2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;ECG2.0=10,A,@~L9~ph10/0 qP10A/0;;ECG2.-=~L3~pP0/0;;ECG2.02=10,A,@!20,B,210,n1!220,n2!~L29~ph10/0 qh20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data15_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'ECG2', '20') + Cell(61654, 'ECG2', '12') + Cell(61654, 'ECG3', '22') + Cell(61654, 'ECG3', '2') + Cell(61654, 'ECG3', '1') + Cell(61654, 'ECG3', '0') + Cell(61654, 'ECG3', '-') + Cell(61654, 'ECG3', '02') + Cell(61654, 'ECG3', '20') + Cell(61654, 'ECG3', '12'));
        Observer.Expect('cells', 'ECG2.20=10,A,110,n1!120,n2!!20,B,!~L29~ph10/0 qc110/10 s c120/10 h20/120 qP20B/120n2;;ECG2.12=10,A,110,n1@!20,B,210,n1!220,n2!~L35~ph10/0 qc110/10 h20/110 qs c210/20 c220/20 P20B/220n2;;ECG3.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2!~L42~ph10/0 qc110/10 c120/10 h20/120 qs c210/20 c220/20 P20B/220n2;;ECG3.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;ECG3.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;ECG3.0=10,A,@~L9~ph10/0 qP10A/0;;ECG3.-=~L3~pP0/0;;ECG3.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;ECG3.20=10,A,110,n1!120,n2@!20,B,@~L29~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;ECG3.12=10,A,110,n1@!20,B,210,n1!220,n2!~L35~ph10/0 qc110/10 h20/110 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data16_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RHP1', '22') + Cell(61654, 'RHP1', '2') + Cell(61654, 'RHP1', '1') + Cell(61654, 'RHP1', '0') + Cell(61654, 'RHP1', '-') + Cell(61654, 'RHP1', '02') + Cell(61654, 'RHP1', '20') + Cell(61654, 'RHP1', '12') + Cell(61654, 'RHG1', '22') + Cell(61654, 'RHG1', '2'));
        Observer.Expect('cells', 'RHP1.22=10,A,110,n1$120,n2@$20,B,210,n1$220,n2@~L42~s ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;RHP1.2=10,A,110,n1$120,n2@~L22~s ph10/0 qc110/10 c120/10 P10A/120n2;;RHP1.1=10,A,110,n1@~L15~s ph10/0 qc110/10 P10A/110n1;;RHP1.0=10,A,@~L9~s ph10/0 qP10A/0;;RHP1.-=~L3~s pP0/0;;RHP1.02=10,A,@$20,B,210,n1$220,n2@~L29~s ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;RHP1.20=10,A,110,n1$120,n2@$20,B,@~L29~s ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;RHP1.12=10,A,110,n1@$20,B,210,n1$220,n2@~L35~s ph10/0 qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;RHG1.22=10,A,110,n1$120,n2@$20,B,210,n1$220,n2@~L42~ps h10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;RHG1.2=10,A,110,n1$120,n2@~L22~ps h10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data17_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RHG1', '1') + Cell(61654, 'RHG1', '0') + Cell(61654, 'RHG1', '-') + Cell(61654, 'RHG1', '02') + Cell(61654, 'RHG1', '20') + Cell(61654, 'RHG1', '12') + Cell(61654, 'RHG2', '22') + Cell(61654, 'RHG2', '2') + Cell(61654, 'RHG2', '1') + Cell(61654, 'RHG2', '0'));
        Observer.Expect('cells', 'RHG1.1=10,A,110,n1@~L15~ps h10/0 qc110/10 P10A/110n1;;RHG1.0=10,A,@~L9~ps h10/0 qP10A/0;;RHG1.-=~L3~pP0/0;;RHG1.02=10,A,@$20,B,210,n1$220,n2@~L29~ps h10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;RHG1.20=10,A,110,n1$120,n2@$20,B,@~L29~ps h10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;RHG1.12=10,A,110,n1@$20,B,210,n1$220,n2@~L35~ps h10/0 qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;RHG2.22=10,A,110,n1!120,n2@!20,B,210,n1$220,n2@~L42~ph10/0 qc110/10 c120/10 s h20/120 qc210/20 c220/20 P20B/220n2;;RHG2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;RHG2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;RHG2.0=10,A,@~L9~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data18_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RHG2', '-') + Cell(61654, 'RHG2', '02') + Cell(61654, 'RHG2', '20') + Cell(61654, 'RHG2', '12') + Cell(61654, 'RHF1', '22') + Cell(61654, 'RHF1', '2') + Cell(61654, 'RHF1', '1') + Cell(61654, 'RHF1', '0') + Cell(61654, 'RHF1', '-') + Cell(61654, 'RHF1', '02'));
        Observer.Expect('cells', 'RHG2.-=~L3~pP0/0;;RHG2.02=10,A,@!20,B,210,n1$220,n2@~L29~ph10/0 qs h20/0 qc210/20 c220/20 P20B/220n2;;RHG2.20=10,A,110,n1!120,n2@!20,B,@~L29~ph10/0 qc110/10 c120/10 s h20/120 qP20B/120n2;;RHG2.12=10,A,110,n1@!20,B,210,n1$220,n2@~L35~ph10/0 qc110/10 s h20/110 qc210/20 c220/20 P20B/220n2;;RHF1.22=10,A,110,n1$120,n2@$20,B,210,n1$220,n2@~L42~ph10/0 s qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;RHF1.2=10,A,110,n1$120,n2@~L22~ph10/0 s qc110/10 c120/10 P10A/120n2;;RHF1.1=10,A,110,n1@~L15~ph10/0 s qc110/10 P10A/110n1;;RHF1.0=10,A,@~L9~ph10/0 s qP10A/0;;RHF1.-=~L3~pP0/0;;RHF1.02=10,A,@$20,B,210,n1$220,n2@~L29~ph10/0 s qh20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data19_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RHF1', '20') + Cell(61654, 'RHF1', '12') + Cell(61654, 'RHF2', '22') + Cell(61654, 'RHF2', '2') + Cell(61654, 'RHF2', '1') + Cell(61654, 'RHF2', '0') + Cell(61654, 'RHF2', '-') + Cell(61654, 'RHF2', '02') + Cell(61654, 'RHF2', '20') + Cell(61654, 'RHF2', '12'));
        Observer.Expect('cells', 'RHF1.20=10,A,110,n1$120,n2@$20,B,@~L29~ph10/0 s qc110/10 c120/10 h20/120 qP20B/120n2;;RHF1.12=10,A,110,n1@$20,B,210,n1$220,n2@~L35~ph10/0 s qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;RHF2.22=10,A,110,n1!120,n2@!20,B,210,n1$220,n2@~L42~ph10/0 qc110/10 c120/10 h20/120 s qc210/20 c220/20 P20B/220n2;;RHF2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;RHF2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;RHF2.0=10,A,@~L9~ph10/0 qP10A/0;;RHF2.-=~L3~pP0/0;;RHF2.02=10,A,@!20,B,210,n1$220,n2@~L29~ph10/0 qh20/0 s qc210/20 c220/20 P20B/220n2;;RHF2.20=10,A,110,n1!120,n2@!20,B,@~L29~ph10/0 qc110/10 c120/10 h20/120 s qP20B/120n2;;RHF2.12=10,A,110,n1@!20,B,210,n1$220,n2@~L35~ph10/0 qc110/10 h20/110 s qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data20_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RCP1', '22') + Cell(61654, 'RCP1', '2') + Cell(61654, 'RCP1', '1') + Cell(61654, 'RCP1', '0') + Cell(61654, 'RCP1', '-') + Cell(61654, 'RCP1', '02') + Cell(61654, 'RCP1', '20') + Cell(61654, 'RCP1', '12') + Cell(61654, 'RCP2', '22') + Cell(61654, 'RCP2', '2'));
        Observer.Expect('cells', 'RCP1.22=10,A,110,n1$120,n2@$20,B,210,n1$220,n2@~L42~ph10/0 s qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;RCP1.2=10,A,110,n1$120,n2@~L22~ph10/0 s qc110/10 c120/10 P10A/120n2;;RCP1.1=10,A,110,n1@~L15~ph10/0 s qc110/10 P10A/110n1;;RCP1.0=10,A,@~L9~ph10/0 s qP10A/0;;RCP1.-=~L3~pP0/0;;RCP1.02=10,A,@$20,B,210,n1$220,n2@~L29~ph10/0 s qh20/0 qc210/20 c220/20 P20B/220n2;;RCP1.20=10,A,110,n1$120,n2@$20,B,@~L29~ph10/0 s qc110/10 c120/10 h20/120 qP20B/120n2;;RCP1.12=10,A,110,n1@$20,B,210,n1$220,n2@~L35~ph10/0 s qc110/10 h20/110 qc210/20 c220/20 P20B/220n2;;RCP2.22=10,A,110,n1!120,n2@!20,B,210,n1$220,n2@~L42~ph10/0 qc110/10 c120/10 h20/120 s qc210/20 c220/20 P20B/220n2;;RCP2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data21_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RCP2', '1') + Cell(61654, 'RCP2', '0') + Cell(61654, 'RCP2', '-') + Cell(61654, 'RCP2', '02') + Cell(61654, 'RCP2', '20') + Cell(61654, 'RCP2', '12') + Cell(61654, 'RCG1', '22') + Cell(61654, 'RCG1', '2') + Cell(61654, 'RCG1', '1') + Cell(61654, 'RCG1', '0'));
        Observer.Expect('cells', 'RCP2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;RCP2.0=10,A,@~L9~ph10/0 qP10A/0;;RCP2.-=~L3~pP0/0;;RCP2.02=10,A,@!20,B,210,n1$220,n2@~L29~ph10/0 qh20/0 s qc210/20 c220/20 P20B/220n2;;RCP2.20=10,A,110,n1!120,n2@!20,B,@~L29~ph10/0 qc110/10 c120/10 h20/120 s qP20B/120n2;;RCP2.12=10,A,110,n1@!20,B,210,n1$220,n2@~L35~ph10/0 qc110/10 h20/110 s qc210/20 c220/20 P20B/220n2;;RCG1.22=10,A,110,n1$120,n2@$20,B,210,n1$220,n2@~L42~ph10/0 qs c110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;RCG1.2=10,A,110,n1$120,n2@~L22~ph10/0 qs c110/10 c120/10 P10A/120n2;;RCG1.1=10,A,110,n1@~L15~ph10/0 qs c110/10 P10A/110n1;;RCG1.0=10,A,@~L9~ph10/0 qP10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data22_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RCG1', '-') + Cell(61654, 'RCG1', '02') + Cell(61654, 'RCG1', '20') + Cell(61654, 'RCG1', '12') + Cell(61654, 'RCG2', '22') + Cell(61654, 'RCG2', '2') + Cell(61654, 'RCG2', '1') + Cell(61654, 'RCG2', '0') + Cell(61654, 'RCG2', '-') + Cell(61654, 'RCG2', '02'));
        Observer.Expect('cells', 'RCG1.-=~L3~pP0/0;;RCG1.02=10,A,@!20,B,210,n1$220,n2@~L29~ph10/0 qh20/0 qs c210/20 c220/20 P20B/220n2;;RCG1.20=10,A,110,n1$120,n2@$20,B,@~L29~ph10/0 qs c110/10 c120/10 h20/120 qP20B/120n2;;RCG1.12=10,A,110,n1@$20,B,210,n1$220,n2@~L35~ph10/0 qs c110/10 h20/110 qc210/20 c220/20 P20B/220n2;;RCG2.22=10,A,110,n1!120,n2@$20,B,210,n1$220,n2@~L42~ph10/0 qc110/10 s c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;RCG2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 s c120/10 P10A/120n2;;RCG2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;RCG2.0=10,A,@~L9~ph10/0 qP10A/0;;RCG2.-=~L3~pP0/0;;RCG2.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data23_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RCG2', '20') + Cell(61654, 'RCG2', '12') + Cell(61654, 'RCG3', '22') + Cell(61654, 'RCG3', '2') + Cell(61654, 'RCG3', '1') + Cell(61654, 'RCG3', '0') + Cell(61654, 'RCG3', '-') + Cell(61654, 'RCG3', '02') + Cell(61654, 'RCG3', '20') + Cell(61654, 'RCG3', '12'));
        Observer.Expect('cells', 'RCG2.20=10,A,110,n1!120,n2@$20,B,@~L29~ph10/0 qc110/10 s c120/10 h20/120 qP20B/120n2;;RCG2.12=10,A,110,n1@!20,B,210,n1$220,n2@~L35~ph10/0 qc110/10 h20/110 qs c210/20 c220/20 P20B/220n2;;RCG3.22=10,A,110,n1!120,n2@!20,B,210,n1$220,n2@~L42~ph10/0 qc110/10 c120/10 h20/120 qs c210/20 c220/20 P20B/220n2;;RCG3.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;RCG3.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;RCG3.0=10,A,@~L9~ph10/0 qP10A/0;;RCG3.-=~L3~pP0/0;;RCG3.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 c220/20 P20B/220n2;;RCG3.20=10,A,110,n1!120,n2@!20,B,@~L29~ph10/0 qc110/10 c120/10 h20/120 qP20B/120n2;;RCG3.12=10,A,110,n1@!20,B,210,n1!220,n2@~L35~ph10/0 qc110/10 h20/110 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data24_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RCF1', '22') + Cell(61654, 'RCF1', '2') + Cell(61654, 'RCF1', '1') + Cell(61654, 'RCF1', '0') + Cell(61654, 'RCF1', '-') + Cell(61654, 'RCF1', '02') + Cell(61654, 'RCF1', '20') + Cell(61654, 'RCF1', '12') + Cell(61654, 'RCF2', '22') + Cell(61654, 'RCF2', '2'));
        Observer.Expect('cells', 'RCF1.22=10,A,110,n1$120,n2@$20,B,210,n1$220,n2@~L42~ph10/0 qc110/10 s c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;RCF1.2=10,A,110,n1$120,n2@~L22~ph10/0 qc110/10 s c120/10 P10A/120n2;;RCF1.1=10,A,110,n1@~L15~ph10/0 qc110/10 s P10A/110n1;;RCF1.0=10,A,@~L9~ph10/0 qP10A/0;;RCF1.-=~L3~pP0/0;;RCF1.02=10,A,@!20,B,210,n1$220,n2@~L29~ph10/0 qh20/0 qc210/20 s c220/20 P20B/220n2;;RCF1.20=10,A,110,n1$120,n2@$20,B,@~L29~ph10/0 qc110/10 s c120/10 h20/120 qP20B/120n2;;RCF1.12=10,A,110,n1@$20,B,210,n1$220,n2@~L35~ph10/0 qc110/10 s h20/110 qc210/20 c220/20 P20B/220n2;;RCF2.22=10,A,110,n1!120,n2@$20,B,210,n1$220,n2@~L42~ph10/0 qc110/10 c120/10 s h20/120 qc210/20 c220/20 P20B/220n2;;RCF2.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 s P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data25_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61654, 'RCF2', '1') + Cell(61654, 'RCF2', '0') + Cell(61654, 'RCF2', '-') + Cell(61654, 'RCF2', '02') + Cell(61654, 'RCF2', '20') + Cell(61654, 'RCF2', '12'));
        Observer.Expect('cells', 'RCF2.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;RCF2.0=10,A,@~L9~ph10/0 qP10A/0;;RCF2.-=~L3~pP0/0;;RCF2.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 c220/20 s P20B/220n2;;RCF2.20=10,A,110,n1!120,n2@$20,B,@~L29~ph10/0 qc110/10 c120/10 s h20/120 qP20B/120n2;;RCF2.12=10,A,110,n1@!20,B,210,n1$220,n2@~L35~ph10/0 qc110/10 h20/110 qc210/20 s c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    local procedure Cell(Port: Integer; Mode: Text; Data: Text): Text
var
        S: Codeunit "XTSA State";
    begin
        exit(S.RunCell(Port, Mode, Data) + ';;');
    end;
}
