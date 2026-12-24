// CLAIM: BreakUnbound in a column and a FieldSeparator equal to the RecordSeparator give the measured text.
// Each cell is "<port mode>.<data>=<exported text>~...": the helper "XTSE State" builds it.
codeunit 61914 "LT XTS Sep Equal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure S4ONEVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61655, 'XH0S', '0') + Cell(61655, 'XH0S', '00') + Cell(61655, 'XH0S', '000') + Cell(61655, 'XH0B', '0') + Cell(61655, 'XH0B', '00') + Cell(61655, 'XH0B', '000') + Cell(61655, 'XH0U', '0') + Cell(61655, 'XH0U', '00') + Cell(61655, 'XH0U', '000') + Cell(61655, 'XH1S', '0'));
        Observer.Expect('cells', 'XH0S.0=A~L4~ph10/0 x0 P10A/0;;XH0S.00=A!20,B~L9~ph10/0 x0 h20/0 P20B/0;;XH0S.000=A!20,B!30,C~L14~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.00=!20,B~L8~ph10/0 x0 h20/0 P20B/0;;XH0B.000=!20,B!30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0U.0=10,A~L7~ph10/0 x0 P10A/0;;XH0U.00=10,A!20,B~L12~ph10/0 x0 h20/0 P20B/0;;XH0U.000=10,A!20,B!30,C~L17~ph10/0 x0 h20/0 h30/0 P30C/0;;XH1S.0=10~L5~ph10/0 x1 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4ONEVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61655, 'XH1S', '00') + Cell(61655, 'XH1S', '000') + Cell(61655, 'XH1B', '0') + Cell(61655, 'XH1B', '00') + Cell(61655, 'XH1B', '000') + Cell(61655, 'XH1U', '0') + Cell(61655, 'XH1U', '00') + Cell(61655, 'XH1U', '000') + Cell(61655, 'XHAS', '0') + Cell(61655, 'XHAS', '00'));
        Observer.Expect('cells', 'XH1S.00=10!20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1S.000=10!20,B!30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.00=10!20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1B.000=10!20,B!30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1U.0=10,A~L7~ph10/0 x1 P10A/0;;XH1U.00=10,A!20,B~L12~ph10/0 x1 h20/0 P20B/0;;XH1U.000=10,A!20,B!30,C~L17~ph10/0 x1 h20/0 h30/0 P30C/0;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=!20,B~L8~ph10/0 x0 x1 h20/0 P20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4ONEVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61655, 'XHAS', '000') + Cell(61655, 'XHAB', '0') + Cell(61655, 'XHAB', '00') + Cell(61655, 'XHAB', '000') + Cell(61655, 'XHAU', '0') + Cell(61655, 'XHAU', '00') + Cell(61655, 'XHAU', '000'));
        Observer.Expect('cells', 'XHAS.000=!20,B!30,C~L13~ph10/0 x0 x1 h20/0 h30/0 P30C/0;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.00=!20,B~L8~ph10/0 x0 h20/0 P20B/0;;XHAB.000=!20,B!30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XHAU.0=10,A~L7~ph10/0 x0 x1 P10A/0;;XHAU.00=10,A!20,B~L12~ph10/0 x0 x1 h20/0 P20B/0;;XHAU.000=10,A!20,B!30,C~L17~ph10/0 x0 x1 h20/0 h30/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4ONEVT_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61656, 'XH0S', '0') + Cell(61656, 'XH0S', '00') + Cell(61656, 'XH0S', '000') + Cell(61656, 'XH0B', '0') + Cell(61656, 'XH0B', '00') + Cell(61656, 'XH0B', '000') + Cell(61656, 'XH0U', '0') + Cell(61656, 'XH0U', '00') + Cell(61656, 'XH0U', '000') + Cell(61656, 'XH1S', '0'));
        Observer.Expect('cells', 'XH0S.0=A~L4~ph10/0 x0 P10A/0;;XH0S.00=A!20,B~L9~ph10/0 x0 h20/0 P20B/0;;XH0S.000=A!20,B!30,C~L14~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.00=!20,B~L8~ph10/0 x0 h20/0 P20B/0;;XH0B.000=!20,B!30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0U.0=10,A~L7~ph10/0 x0 P10A/0;;XH0U.00=10,A!20,B~L12~ph10/0 x0 h20/0 P20B/0;;XH0U.000=10,A!20,B!30,C~L17~ph10/0 x0 h20/0 h30/0 P30C/0;;XH1S.0=10~L5~ph10/0 x1 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4ONEVT_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61656, 'XH1S', '00') + Cell(61656, 'XH1S', '000') + Cell(61656, 'XH1B', '0') + Cell(61656, 'XH1B', '00') + Cell(61656, 'XH1B', '000') + Cell(61656, 'XH1U', '0') + Cell(61656, 'XH1U', '00') + Cell(61656, 'XH1U', '000') + Cell(61656, 'XHAS', '0') + Cell(61656, 'XHAS', '00'));
        Observer.Expect('cells', 'XH1S.00=10!20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1S.000=10!20,B!30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.00=10!20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1B.000=10!20,B!30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1U.0=10,A~L7~ph10/0 x1 P10A/0;;XH1U.00=10,A!20,B~L12~ph10/0 x1 h20/0 P20B/0;;XH1U.000=10,A!20,B!30,C~L17~ph10/0 x1 h20/0 h30/0 P30C/0;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=!20,B~L8~ph10/0 x0 x1 h20/0 P20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4ONEVT_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61656, 'XHAS', '000') + Cell(61656, 'XHAB', '0') + Cell(61656, 'XHAB', '00') + Cell(61656, 'XHAB', '000') + Cell(61656, 'XHAU', '0') + Cell(61656, 'XHAU', '00') + Cell(61656, 'XHAU', '000'));
        Observer.Expect('cells', 'XHAS.000=!20,B!30,C~L13~ph10/0 x0 x1 h20/0 h30/0 P30C/0;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.00=!20,B~L8~ph10/0 x0 h20/0 P20B/0;;XHAB.000=!20,B!30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XHAU.0=10,A~L7~ph10/0 x0 x1 P10A/0;;XHAU.00=10,A!20,B~L12~ph10/0 x0 x1 h20/0 P20B/0;;XHAU.000=10,A!20,B!30,C~L17~ph10/0 x0 x1 h20/0 h30/0 P30C/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XH0S', '1') + Cell(61657, 'XH0S', '22') + Cell(61657, 'XH0S', '0') + Cell(61657, 'XH0S', '2') + Cell(61657, 'XH0S', '02') + Cell(61657, 'XH0S', '-') + Cell(61657, 'XH0B', '1') + Cell(61657, 'XH0B', '22') + Cell(61657, 'XH0B', '0') + Cell(61657, 'XH0B', '2'));
        Observer.Expect('cells', 'XH0S.1=A@110,n1~L11~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A!20,B@210,n1!220,n2~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0S.0=A@~L5~ph10/0 x0 qP10A/0;;XH0S.2=A@110,n1!120,n2~L18~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0S.02=A!20,B@210,n1!220,n2~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0S.-=@~L4~pqP0/0;;XH0B.1=@110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XH0B.22=!20,B@210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=@~L4~ph10/0 x0 qP10A/0;;XH0B.2=@110,n1!120,n2~L17~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XH0B', '02') + Cell(61657, 'XH0B', '-') + Cell(61657, 'XH0U', '1') + Cell(61657, 'XH0U', '22') + Cell(61657, 'XH0U', '0') + Cell(61657, 'XH0U', '2') + Cell(61657, 'XH0U', '02') + Cell(61657, 'XH0U', '-') + Cell(61657, 'XH1S', '1') + Cell(61657, 'XH1S', '22'));
        Observer.Expect('cells', 'XH0B.02=!20,B@210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.-=@~L4~pqP0/0;;XH0U.1=10,A@110,n1~L14~ph10/0 x0 qc110/10 P10A/110n1;;XH0U.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0U.0=10,A@~L8~ph10/0 x0 qP10A/0;;XH0U.2=10,A@110,n1!120,n2~L21~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0U.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0U.-=@~L4~pqP0/0;;XH1S.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10!20,B@210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XH1S', '0') + Cell(61657, 'XH1S', '2') + Cell(61657, 'XH1S', '02') + Cell(61657, 'XH1S', '-') + Cell(61657, 'XH1B', '1') + Cell(61657, 'XH1B', '22') + Cell(61657, 'XH1B', '0') + Cell(61657, 'XH1B', '2') + Cell(61657, 'XH1B', '02') + Cell(61657, 'XH1B', '-'));
        Observer.Expect('cells', 'XH1S.0=10@~L6~ph10/0 x1 qP10A/0;;XH1S.2=10@110,n1!120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1S.02=10!20,B@210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1S.-=@~L4~pqP0/0;;XH1B.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1B.22=10!20,B@210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10@~L6~ph10/0 x1 qP10A/0;;XH1B.2=10@110,n1!120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1B.02=10!20,B@210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XH1U', '1') + Cell(61657, 'XH1U', '22') + Cell(61657, 'XH1U', '0') + Cell(61657, 'XH1U', '2') + Cell(61657, 'XH1U', '02') + Cell(61657, 'XH1U', '-') + Cell(61657, 'XHAS', '1') + Cell(61657, 'XHAS', '22') + Cell(61657, 'XHAS', '0') + Cell(61657, 'XHAS', '2'));
        Observer.Expect('cells', 'XH1U.1=10,A@110,n1~L14~ph10/0 x1 qc110/10 P10A/110n1;;XH1U.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1U.0=10,A@~L8~ph10/0 x1 qP10A/0;;XH1U.2=10,A@110,n1!120,n2~L21~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1U.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1U.-=@~L4~pqP0/0;;XHAS.1=@110,n1~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=!20,B@210,n1!220,n2~L22~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=@110,n1!120,n2~L17~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XHAS', '02') + Cell(61657, 'XHAS', '-') + Cell(61657, 'XHAB', '1') + Cell(61657, 'XHAB', '22') + Cell(61657, 'XHAB', '0') + Cell(61657, 'XHAB', '2') + Cell(61657, 'XHAB', '02') + Cell(61657, 'XHAB', '-') + Cell(61657, 'XHAU', '1') + Cell(61657, 'XHAU', '22'));
        Observer.Expect('cells', 'XHAS.02=!20,B@210,n1!220,n2~L22~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.-=@~L4~pqP0/0;;XHAB.1=@110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XHAB.22=!20,B@210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.0=@~L4~ph10/0 x0 qP10A/0;;XHAB.2=@110,n1!120,n2~L17~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XHAB.02=!20,B@210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.-=@~L4~pqP0/0;;XHAU.1=10,A@110,n1~L14~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAU.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XHAU', '0') + Cell(61657, 'XHAU', '2') + Cell(61657, 'XHAU', '02') + Cell(61657, 'XHAU', '-') + Cell(61657, 'XC0S', '1') + Cell(61657, 'XC0S', '22') + Cell(61657, 'XC0S', '0') + Cell(61657, 'XC0S', '2') + Cell(61657, 'XC0S', '02') + Cell(61657, 'XC0S', '-'));
        Observer.Expect('cells', 'XHAU.0=10,A@~L8~ph10/0 x0 x1 qP10A/0;;XHAU.2=10,A@110,n1!120,n2~L21~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;XHAU.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAU.-=@~L4~pqP0/0;;XC0S.1=10,A@n1~L10~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A!20,B@n1!220,n2~L22~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A@~L8~ph10/0 qP10A/0;;XC0S.2=10,A@n1!120,n2~L17~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0S.02=10,A!20,B@n1!220,n2~L22~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XC0B', '1') + Cell(61657, 'XC0B', '22') + Cell(61657, 'XC0B', '0') + Cell(61657, 'XC0B', '2') + Cell(61657, 'XC0B', '02') + Cell(61657, 'XC0B', '-') + Cell(61657, 'XC0U', '1') + Cell(61657, 'XC0U', '22') + Cell(61657, 'XC0U', '0') + Cell(61657, 'XC0U', '2'));
        Observer.Expect('cells', 'XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.0=10,A@~L8~ph10/0 qP10A/0;;XC0B.2=10,A@!120,n2~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0B.02=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.-=@~L4~pqP0/0;;XC0U.1=10,A@110,n1~L14~ph10/0 qc110/10 x0 P10A/110n1;;XC0U.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0U.0=10,A@~L8~ph10/0 qP10A/0;;XC0U.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XC0U', '02') + Cell(61657, 'XC0U', '-') + Cell(61657, 'XC1S', '1') + Cell(61657, 'XC1S', '22') + Cell(61657, 'XC1S', '0') + Cell(61657, 'XC1S', '2') + Cell(61657, 'XC1S', '02') + Cell(61657, 'XC1S', '-') + Cell(61657, 'XC1B', '1') + Cell(61657, 'XC1B', '22'));
        Observer.Expect('cells', 'XC0U.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0U.-=@~L4~pqP0/0;;XC1S.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A!20,B@210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A@~L8~ph10/0 qP10A/0;;XC1S.2=10,A@110!120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1S.02=10,A!20,B@210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.-=@~L4~pqP0/0;;XC1B.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A!20,B@210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XC1B', '0') + Cell(61657, 'XC1B', '2') + Cell(61657, 'XC1B', '02') + Cell(61657, 'XC1B', '-') + Cell(61657, 'XC1U', '1') + Cell(61657, 'XC1U', '22') + Cell(61657, 'XC1U', '0') + Cell(61657, 'XC1U', '2') + Cell(61657, 'XC1U', '02') + Cell(61657, 'XC1U', '-'));
        Observer.Expect('cells', 'XC1B.0=10,A@~L8~ph10/0 qP10A/0;;XC1B.2=10,A@110!120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1B.02=10,A!20,B@210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.-=@~L4~pqP0/0;;XC1U.1=10,A@110,n1~L14~ph10/0 qc110/10 x1 P10A/110n1;;XC1U.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1U.0=10,A@~L8~ph10/0 qP10A/0;;XC1U.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1U.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1U.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XCAS', '1') + Cell(61657, 'XCAS', '22') + Cell(61657, 'XCAS', '0') + Cell(61657, 'XCAS', '2') + Cell(61657, 'XCAS', '02') + Cell(61657, 'XCAS', '-') + Cell(61657, 'XCAB', '1') + Cell(61657, 'XCAB', '22') + Cell(61657, 'XCAB', '0') + Cell(61657, 'XCAB', '2'));
        Observer.Expect('cells', 'XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A@~L8~ph10/0 qP10A/0;;XCAS.2=10,A@!120,n2~L15~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAS.02=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.-=@~L4~pqP0/0;;XCAB.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XCAB.22=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.0=10,A@~L8~ph10/0 qP10A/0;;XCAB.2=10,A@!120,n2~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61657, 'XCAB', '02') + Cell(61657, 'XCAB', '-') + Cell(61657, 'XCAU', '1') + Cell(61657, 'XCAU', '22') + Cell(61657, 'XCAU', '0') + Cell(61657, 'XCAU', '2') + Cell(61657, 'XCAU', '02') + Cell(61657, 'XCAU', '-'));
        Observer.Expect('cells', 'XCAB.02=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.-=@~L4~pqP0/0;;XCAU.1=10,A@110,n1~L14~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAU.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAU.0=10,A@~L8~ph10/0 qP10A/0;;XCAU.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAU.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAU.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XH0S', '1') + Cell(61658, 'XH0S', '22') + Cell(61658, 'XH0S', '0') + Cell(61658, 'XH0S', '2') + Cell(61658, 'XH0S', '02') + Cell(61658, 'XH0S', '-') + Cell(61658, 'XH0B', '1') + Cell(61658, 'XH0B', '22') + Cell(61658, 'XH0B', '0') + Cell(61658, 'XH0B', '2'));
        Observer.Expect('cells', 'XH0S.1=A@110,n1~L11~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A!20,B@210,n1!220,n2~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0S.0=A@~L5~ph10/0 x0 qP10A/0;;XH0S.2=A@110,n1!120,n2~L18~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0S.02=A!20,B@210,n1!220,n2~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0S.-=@~L4~pqP0/0;;XH0B.1=@110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XH0B.22=!20,B@210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=@~L4~ph10/0 x0 qP10A/0;;XH0B.2=@110,n1!120,n2~L17~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XH0B', '02') + Cell(61658, 'XH0B', '-') + Cell(61658, 'XH0U', '1') + Cell(61658, 'XH0U', '22') + Cell(61658, 'XH0U', '0') + Cell(61658, 'XH0U', '2') + Cell(61658, 'XH0U', '02') + Cell(61658, 'XH0U', '-') + Cell(61658, 'XH1S', '1') + Cell(61658, 'XH1S', '22'));
        Observer.Expect('cells', 'XH0B.02=!20,B@210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.-=@~L4~pqP0/0;;XH0U.1=10,A@110,n1~L14~ph10/0 x0 qc110/10 P10A/110n1;;XH0U.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0U.0=10,A@~L8~ph10/0 x0 qP10A/0;;XH0U.2=10,A@110,n1!120,n2~L21~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0U.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0U.-=@~L4~pqP0/0;;XH1S.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10!20,B@210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XH1S', '0') + Cell(61658, 'XH1S', '2') + Cell(61658, 'XH1S', '02') + Cell(61658, 'XH1S', '-') + Cell(61658, 'XH1B', '1') + Cell(61658, 'XH1B', '22') + Cell(61658, 'XH1B', '0') + Cell(61658, 'XH1B', '2') + Cell(61658, 'XH1B', '02') + Cell(61658, 'XH1B', '-'));
        Observer.Expect('cells', 'XH1S.0=10@~L6~ph10/0 x1 qP10A/0;;XH1S.2=10@110,n1!120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1S.02=10!20,B@210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1S.-=@~L4~pqP0/0;;XH1B.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1B.22=10!20,B@210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10@~L6~ph10/0 x1 qP10A/0;;XH1B.2=10@110,n1!120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1B.02=10!20,B@210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XH1U', '1') + Cell(61658, 'XH1U', '22') + Cell(61658, 'XH1U', '0') + Cell(61658, 'XH1U', '2') + Cell(61658, 'XH1U', '02') + Cell(61658, 'XH1U', '-') + Cell(61658, 'XHAS', '1') + Cell(61658, 'XHAS', '22') + Cell(61658, 'XHAS', '0') + Cell(61658, 'XHAS', '2'));
        Observer.Expect('cells', 'XH1U.1=10,A@110,n1~L14~ph10/0 x1 qc110/10 P10A/110n1;;XH1U.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1U.0=10,A@~L8~ph10/0 x1 qP10A/0;;XH1U.2=10,A@110,n1!120,n2~L21~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1U.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1U.-=@~L4~pqP0/0;;XHAS.1=@110,n1~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=!20,B@210,n1!220,n2~L22~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=@110,n1!120,n2~L17~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XHAS', '02') + Cell(61658, 'XHAS', '-') + Cell(61658, 'XHAB', '1') + Cell(61658, 'XHAB', '22') + Cell(61658, 'XHAB', '0') + Cell(61658, 'XHAB', '2') + Cell(61658, 'XHAB', '02') + Cell(61658, 'XHAB', '-') + Cell(61658, 'XHAU', '1') + Cell(61658, 'XHAU', '22'));
        Observer.Expect('cells', 'XHAS.02=!20,B@210,n1!220,n2~L22~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.-=@~L4~pqP0/0;;XHAB.1=@110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XHAB.22=!20,B@210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.0=@~L4~ph10/0 x0 qP10A/0;;XHAB.2=@110,n1!120,n2~L17~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XHAB.02=!20,B@210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.-=@~L4~pqP0/0;;XHAU.1=10,A@110,n1~L14~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAU.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XHAU', '0') + Cell(61658, 'XHAU', '2') + Cell(61658, 'XHAU', '02') + Cell(61658, 'XHAU', '-') + Cell(61658, 'XC0S', '1') + Cell(61658, 'XC0S', '22') + Cell(61658, 'XC0S', '0') + Cell(61658, 'XC0S', '2') + Cell(61658, 'XC0S', '02') + Cell(61658, 'XC0S', '-'));
        Observer.Expect('cells', 'XHAU.0=10,A@~L8~ph10/0 x0 x1 qP10A/0;;XHAU.2=10,A@110,n1!120,n2~L21~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;XHAU.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAU.-=@~L4~pqP0/0;;XC0S.1=10,A@n1~L10~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A!20,B@n1!220,n2~L22~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A@~L8~ph10/0 qP10A/0;;XC0S.2=10,A@n1!120,n2~L17~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0S.02=10,A!20,B@n1!220,n2~L22~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XC0B', '1') + Cell(61658, 'XC0B', '22') + Cell(61658, 'XC0B', '0') + Cell(61658, 'XC0B', '2') + Cell(61658, 'XC0B', '02') + Cell(61658, 'XC0B', '-') + Cell(61658, 'XC0U', '1') + Cell(61658, 'XC0U', '22') + Cell(61658, 'XC0U', '0') + Cell(61658, 'XC0U', '2'));
        Observer.Expect('cells', 'XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.0=10,A@~L8~ph10/0 qP10A/0;;XC0B.2=10,A@!120,n2~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0B.02=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.-=@~L4~pqP0/0;;XC0U.1=10,A@110,n1~L14~ph10/0 qc110/10 x0 P10A/110n1;;XC0U.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0U.0=10,A@~L8~ph10/0 qP10A/0;;XC0U.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XC0U', '02') + Cell(61658, 'XC0U', '-') + Cell(61658, 'XC1S', '1') + Cell(61658, 'XC1S', '22') + Cell(61658, 'XC1S', '0') + Cell(61658, 'XC1S', '2') + Cell(61658, 'XC1S', '02') + Cell(61658, 'XC1S', '-') + Cell(61658, 'XC1B', '1') + Cell(61658, 'XC1B', '22'));
        Observer.Expect('cells', 'XC0U.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0U.-=@~L4~pqP0/0;;XC1S.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A!20,B@210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A@~L8~ph10/0 qP10A/0;;XC1S.2=10,A@110!120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1S.02=10,A!20,B@210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.-=@~L4~pqP0/0;;XC1B.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A!20,B@210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XC1B', '0') + Cell(61658, 'XC1B', '2') + Cell(61658, 'XC1B', '02') + Cell(61658, 'XC1B', '-') + Cell(61658, 'XC1U', '1') + Cell(61658, 'XC1U', '22') + Cell(61658, 'XC1U', '0') + Cell(61658, 'XC1U', '2') + Cell(61658, 'XC1U', '02') + Cell(61658, 'XC1U', '-'));
        Observer.Expect('cells', 'XC1B.0=10,A@~L8~ph10/0 qP10A/0;;XC1B.2=10,A@110!120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1B.02=10,A!20,B@210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.-=@~L4~pqP0/0;;XC1U.1=10,A@110,n1~L14~ph10/0 qc110/10 x1 P10A/110n1;;XC1U.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1U.0=10,A@~L8~ph10/0 qP10A/0;;XC1U.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1U.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1U.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XCAS', '1') + Cell(61658, 'XCAS', '22') + Cell(61658, 'XCAS', '0') + Cell(61658, 'XCAS', '2') + Cell(61658, 'XCAS', '02') + Cell(61658, 'XCAS', '-') + Cell(61658, 'XCAB', '1') + Cell(61658, 'XCAB', '22') + Cell(61658, 'XCAB', '0') + Cell(61658, 'XCAB', '2'));
        Observer.Expect('cells', 'XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A@~L8~ph10/0 qP10A/0;;XCAS.2=10,A@!120,n2~L15~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAS.02=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.-=@~L4~pqP0/0;;XCAB.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XCAB.22=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.0=10,A@~L8~ph10/0 qP10A/0;;XCAB.2=10,A@!120,n2~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61658, 'XCAB', '02') + Cell(61658, 'XCAB', '-') + Cell(61658, 'XCAU', '1') + Cell(61658, 'XCAU', '22') + Cell(61658, 'XCAU', '0') + Cell(61658, 'XCAU', '2') + Cell(61658, 'XCAU', '02') + Cell(61658, 'XCAU', '-'));
        Observer.Expect('cells', 'XCAB.02=10,A!20,B@!220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.-=@~L4~pqP0/0;;XCAU.1=10,A@110,n1~L14~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAU.22=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAU.0=10,A@~L8~ph10/0 qP10A/0;;XCAU.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAU.02=10,A!20,B@210,n1!220,n2~L26~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAU.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XH0S', '1') + Cell(61659, 'XH0S', '22') + Cell(61659, 'XH0S', '0') + Cell(61659, 'XH0S', '2') + Cell(61659, 'XH0S', '02') + Cell(61659, 'XH0S', '-') + Cell(61659, 'XH0B', '1') + Cell(61659, 'XH0B', '22') + Cell(61659, 'XH0B', '0') + Cell(61659, 'XH0B', '2'));
        Observer.Expect('cells', 'XH0S.1=A,110,n1@~L12~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A,110,n1!120,n2@!20,B,210,n1!220,n2@~L39~ph10/0 x0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH0S.0=A,@~L6~ph10/0 x0 qP10A/0;;XH0S.2=A,110,n1!120,n2@~L19~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0S.02=A,@!20,B,210,n1!220,n2@~L26~ph10/0 x0 qh20/0 qc210/20 c220/20 P20B/220n2;;XH0S.-=~L3~pP0/0;;XH0B.1=~L3~ph10/0 x0 P10A/0;;XH0B.22=!20,B,210,n1!220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.2=~L3~ph10/0 x0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XH0B', '02') + Cell(61659, 'XH0B', '-') + Cell(61659, 'XH0U', '1') + Cell(61659, 'XH0U', '22') + Cell(61659, 'XH0U', '0') + Cell(61659, 'XH0U', '2') + Cell(61659, 'XH0U', '02') + Cell(61659, 'XH0U', '-') + Cell(61659, 'XH1S', '1') + Cell(61659, 'XH1S', '22'));
        Observer.Expect('cells', 'XH0B.02=!20,B,210,n1!220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.-=~L3~pP0/0;;XH0U.1=10,A,110,n1@~L15~ph10/0 x0 qc110/10 P10A/110n1;;XH0U.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 x0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH0U.0=10,A,@~L9~ph10/0 x0 qP10A/0;;XH0U.2=10,A,110,n1!120,n2@~L22~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0U.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 x0 qh20/0 qc210/20 c220/20 P20B/220n2;;XH0U.-=~L3~pP0/0;;XH1S.1=10,110,n1@~L13~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10,110,n1!120,n2@!20,B,210,n1!220,n2@~L40~ph10/0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XH1S', '0') + Cell(61659, 'XH1S', '2') + Cell(61659, 'XH1S', '02') + Cell(61659, 'XH1S', '-') + Cell(61659, 'XH1B', '1') + Cell(61659, 'XH1B', '22') + Cell(61659, 'XH1B', '0') + Cell(61659, 'XH1B', '2') + Cell(61659, 'XH1B', '02') + Cell(61659, 'XH1B', '-'));
        Observer.Expect('cells', 'XH1S.0=10,@~L7~ph10/0 x1 qP10A/0;;XH1S.2=10,110,n1!120,n2@~L20~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1S.02=10,@!20,B,210,n1!220,n2@~L27~ph10/0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XH1S.-=~L3~pP0/0;;XH1B.1=10~L5~ph10/0 x1 P10A/0;;XH1B.22=10!20,B,210,n1!220,n2@~L25~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.2=10~L5~ph10/0 x1 P10A/0;;XH1B.02=10!20,B,210,n1!220,n2@~L25~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XH1U', '1') + Cell(61659, 'XH1U', '22') + Cell(61659, 'XH1U', '0') + Cell(61659, 'XH1U', '2') + Cell(61659, 'XH1U', '02') + Cell(61659, 'XH1U', '-') + Cell(61659, 'XHAS', '1') + Cell(61659, 'XHAS', '22') + Cell(61659, 'XHAS', '0') + Cell(61659, 'XHAS', '2'));
        Observer.Expect('cells', 'XH1U.1=10,A,110,n1@~L15~ph10/0 x1 qc110/10 P10A/110n1;;XH1U.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH1U.0=10,A,@~L9~ph10/0 x1 qP10A/0;;XH1U.2=10,A,110,n1!120,n2@~L22~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1U.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XH1U.-=~L3~pP0/0;;XHAS.1=110,n1@~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=110,n1!120,n2@!20,B,210,n1!220,n2@~L37~ph10/0 x0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=110,n1!120,n2@~L17~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XHAS', '02') + Cell(61659, 'XHAS', '-') + Cell(61659, 'XHAB', '1') + Cell(61659, 'XHAB', '22') + Cell(61659, 'XHAB', '0') + Cell(61659, 'XHAB', '2') + Cell(61659, 'XHAB', '02') + Cell(61659, 'XHAB', '-') + Cell(61659, 'XHAU', '1') + Cell(61659, 'XHAU', '22'));
        Observer.Expect('cells', 'XHAS.02=@!20,B,210,n1!220,n2@~L24~ph10/0 x0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XHAS.-=~L3~pP0/0;;XHAB.1=~L3~ph10/0 x0 P10A/0;;XHAB.22=!20,B,210,n1!220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.2=~L3~ph10/0 x0 P10A/0;;XHAB.02=!20,B,210,n1!220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.-=~L3~pP0/0;;XHAU.1=10,A,110,n1@~L15~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAU.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 x0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XHAU', '0') + Cell(61659, 'XHAU', '2') + Cell(61659, 'XHAU', '02') + Cell(61659, 'XHAU', '-') + Cell(61659, 'XC0S', '1') + Cell(61659, 'XC0S', '22') + Cell(61659, 'XC0S', '0') + Cell(61659, 'XC0S', '2') + Cell(61659, 'XC0S', '02') + Cell(61659, 'XC0S', '-'));
        Observer.Expect('cells', 'XHAU.0=10,A,@~L9~ph10/0 x0 x1 qP10A/0;;XHAU.2=10,A,110,n1!120,n2@~L22~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;XHAU.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 x0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XHAU.-=~L3~pP0/0;;XC0S.1=10,A,n1@~L11~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A,n1!120,n2@!20,B,n1!220,n2@~L34~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A,@~L9~ph10/0 qP10A/0;;XC0S.2=10,A,n1!120,n2@~L18~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0S.02=10,A,@!20,B,n1!220,n2@~L25~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XC0B', '1') + Cell(61659, 'XC0B', '22') + Cell(61659, 'XC0B', '0') + Cell(61659, 'XC0B', '2') + Cell(61659, 'XC0B', '02') + Cell(61659, 'XC0B', '-') + Cell(61659, 'XC0U', '1') + Cell(61659, 'XC0U', '22') + Cell(61659, 'XC0U', '0') + Cell(61659, 'XC0U', '2'));
        Observer.Expect('cells', 'XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A!120,n2@!20,B!220,n2@~L28~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0B.0=10,A,@~L9~ph10/0 qP10A/0;;XC0B.2=10,A!120,n2@~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0B.02=10,A,@!20,B!220,n2@~L22~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.-=~L3~pP0/0;;XC0U.1=10,A,110,n1@~L15~ph10/0 qc110/10 x0 P10A/110n1;;XC0U.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0U.0=10,A,@~L9~ph10/0 qP10A/0;;XC0U.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XC0U', '02') + Cell(61659, 'XC0U', '-') + Cell(61659, 'XC1S', '1') + Cell(61659, 'XC1S', '22') + Cell(61659, 'XC1S', '0') + Cell(61659, 'XC1S', '2') + Cell(61659, 'XC1S', '02') + Cell(61659, 'XC1S', '-') + Cell(61659, 'XC1B', '1') + Cell(61659, 'XC1B', '22'));
        Observer.Expect('cells', 'XC0U.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0U.-=~L3~pP0/0;;XC1S.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A,110!120,n2@!20,B,210!220,n2@~L36~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A,@~L9~ph10/0 qP10A/0;;XC1S.2=10,A,110!120,n2@~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1S.02=10,A,@!20,B,210!220,n2@~L26~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.-=~L3~pP0/0;;XC1B.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A,110!120,n2@!20,B,210!220,n2@~L36~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XC1B', '0') + Cell(61659, 'XC1B', '2') + Cell(61659, 'XC1B', '02') + Cell(61659, 'XC1B', '-') + Cell(61659, 'XC1U', '1') + Cell(61659, 'XC1U', '22') + Cell(61659, 'XC1U', '0') + Cell(61659, 'XC1U', '2') + Cell(61659, 'XC1U', '02') + Cell(61659, 'XC1U', '-'));
        Observer.Expect('cells', 'XC1B.0=10,A,@~L9~ph10/0 qP10A/0;;XC1B.2=10,A,110!120,n2@~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1B.02=10,A,@!20,B,210!220,n2@~L26~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.-=~L3~pP0/0;;XC1U.1=10,A,110,n1@~L15~ph10/0 qc110/10 x1 P10A/110n1;;XC1U.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1U.0=10,A,@~L9~ph10/0 qP10A/0;;XC1U.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1U.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1U.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XCAS', '1') + Cell(61659, 'XCAS', '22') + Cell(61659, 'XCAS', '0') + Cell(61659, 'XCAS', '2') + Cell(61659, 'XCAS', '02') + Cell(61659, 'XCAS', '-') + Cell(61659, 'XCAB', '1') + Cell(61659, 'XCAB', '22') + Cell(61659, 'XCAB', '0') + Cell(61659, 'XCAB', '2'));
        Observer.Expect('cells', 'XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A!120,n2@!20,B!220,n2@~L28~ph10/0 qc110/10 x0 x1 c120/10 h20/120 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A,@~L9~ph10/0 qP10A/0;;XCAS.2=10,A!120,n2@~L15~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAS.02=10,A,@!20,B!220,n2@~L22~ph10/0 qh20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.-=~L3~pP0/0;;XCAB.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XCAB.22=10,A!120,n2@!20,B!220,n2@~L28~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XCAB.0=10,A,@~L9~ph10/0 qP10A/0;;XCAB.2=10,A!120,n2@~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61659, 'XCAB', '02') + Cell(61659, 'XCAB', '-') + Cell(61659, 'XCAU', '1') + Cell(61659, 'XCAU', '22') + Cell(61659, 'XCAU', '0') + Cell(61659, 'XCAU', '2') + Cell(61659, 'XCAU', '02') + Cell(61659, 'XCAU', '-'));
        Observer.Expect('cells', 'XCAB.02=10,A,@!20,B!220,n2@~L22~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.-=~L3~pP0/0;;XCAU.1=10,A,110,n1@~L15~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAU.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 qc110/10 x0 x1 c120/10 h20/120 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAU.0=10,A,@~L9~ph10/0 qP10A/0;;XCAU.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAU.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAU.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XH0S', '1') + Cell(61660, 'XH0S', '22') + Cell(61660, 'XH0S', '0') + Cell(61660, 'XH0S', '2') + Cell(61660, 'XH0S', '02') + Cell(61660, 'XH0S', '-') + Cell(61660, 'XH0B', '1') + Cell(61660, 'XH0B', '22') + Cell(61660, 'XH0B', '0') + Cell(61660, 'XH0B', '2'));
        Observer.Expect('cells', 'XH0S.1=A,110,n1@~L12~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A,110,n1!120,n2@!20,B,210,n1!220,n2@~L39~ph10/0 x0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH0S.0=A,@~L6~ph10/0 x0 qP10A/0;;XH0S.2=A,110,n1!120,n2@~L19~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0S.02=A,@!20,B,210,n1!220,n2@~L26~ph10/0 x0 qh20/0 qc210/20 c220/20 P20B/220n2;;XH0S.-=~L3~pP0/0;;XH0B.1=~L3~ph10/0 x0 P10A/0;;XH0B.22=!20,B,210,n1!220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.2=~L3~ph10/0 x0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XH0B', '02') + Cell(61660, 'XH0B', '-') + Cell(61660, 'XH0U', '1') + Cell(61660, 'XH0U', '22') + Cell(61660, 'XH0U', '0') + Cell(61660, 'XH0U', '2') + Cell(61660, 'XH0U', '02') + Cell(61660, 'XH0U', '-') + Cell(61660, 'XH1S', '1') + Cell(61660, 'XH1S', '22'));
        Observer.Expect('cells', 'XH0B.02=!20,B,210,n1!220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.-=~L3~pP0/0;;XH0U.1=10,A,110,n1@~L15~ph10/0 x0 qc110/10 P10A/110n1;;XH0U.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 x0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH0U.0=10,A,@~L9~ph10/0 x0 qP10A/0;;XH0U.2=10,A,110,n1!120,n2@~L22~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0U.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 x0 qh20/0 qc210/20 c220/20 P20B/220n2;;XH0U.-=~L3~pP0/0;;XH1S.1=10,110,n1@~L13~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10,110,n1!120,n2@!20,B,210,n1!220,n2@~L40~ph10/0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XH1S', '0') + Cell(61660, 'XH1S', '2') + Cell(61660, 'XH1S', '02') + Cell(61660, 'XH1S', '-') + Cell(61660, 'XH1B', '1') + Cell(61660, 'XH1B', '22') + Cell(61660, 'XH1B', '0') + Cell(61660, 'XH1B', '2') + Cell(61660, 'XH1B', '02') + Cell(61660, 'XH1B', '-'));
        Observer.Expect('cells', 'XH1S.0=10,@~L7~ph10/0 x1 qP10A/0;;XH1S.2=10,110,n1!120,n2@~L20~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1S.02=10,@!20,B,210,n1!220,n2@~L27~ph10/0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XH1S.-=~L3~pP0/0;;XH1B.1=10~L5~ph10/0 x1 P10A/0;;XH1B.22=10!20,B,210,n1!220,n2@~L25~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.2=10~L5~ph10/0 x1 P10A/0;;XH1B.02=10!20,B,210,n1!220,n2@~L25~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XH1U', '1') + Cell(61660, 'XH1U', '22') + Cell(61660, 'XH1U', '0') + Cell(61660, 'XH1U', '2') + Cell(61660, 'XH1U', '02') + Cell(61660, 'XH1U', '-') + Cell(61660, 'XHAS', '1') + Cell(61660, 'XHAS', '22') + Cell(61660, 'XHAS', '0') + Cell(61660, 'XHAS', '2'));
        Observer.Expect('cells', 'XH1U.1=10,A,110,n1@~L15~ph10/0 x1 qc110/10 P10A/110n1;;XH1U.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH1U.0=10,A,@~L9~ph10/0 x1 qP10A/0;;XH1U.2=10,A,110,n1!120,n2@~L22~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1U.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XH1U.-=~L3~pP0/0;;XHAS.1=110,n1@~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=110,n1!120,n2@!20,B,210,n1!220,n2@~L37~ph10/0 x0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=110,n1!120,n2@~L17~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XHAS', '02') + Cell(61660, 'XHAS', '-') + Cell(61660, 'XHAB', '1') + Cell(61660, 'XHAB', '22') + Cell(61660, 'XHAB', '0') + Cell(61660, 'XHAB', '2') + Cell(61660, 'XHAB', '02') + Cell(61660, 'XHAB', '-') + Cell(61660, 'XHAU', '1') + Cell(61660, 'XHAU', '22'));
        Observer.Expect('cells', 'XHAS.02=@!20,B,210,n1!220,n2@~L24~ph10/0 x0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XHAS.-=~L3~pP0/0;;XHAB.1=~L3~ph10/0 x0 P10A/0;;XHAB.22=!20,B,210,n1!220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.2=~L3~ph10/0 x0 P10A/0;;XHAB.02=!20,B,210,n1!220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.-=~L3~pP0/0;;XHAU.1=10,A,110,n1@~L15~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAU.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 x0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XHAU', '0') + Cell(61660, 'XHAU', '2') + Cell(61660, 'XHAU', '02') + Cell(61660, 'XHAU', '-') + Cell(61660, 'XC0S', '1') + Cell(61660, 'XC0S', '22') + Cell(61660, 'XC0S', '0') + Cell(61660, 'XC0S', '2') + Cell(61660, 'XC0S', '02') + Cell(61660, 'XC0S', '-'));
        Observer.Expect('cells', 'XHAU.0=10,A,@~L9~ph10/0 x0 x1 qP10A/0;;XHAU.2=10,A,110,n1!120,n2@~L22~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;XHAU.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 x0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XHAU.-=~L3~pP0/0;;XC0S.1=10,A,n1@~L11~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A,n1!120,n2@!20,B,n1!220,n2@~L34~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A,@~L9~ph10/0 qP10A/0;;XC0S.2=10,A,n1!120,n2@~L18~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0S.02=10,A,@!20,B,n1!220,n2@~L25~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XC0B', '1') + Cell(61660, 'XC0B', '22') + Cell(61660, 'XC0B', '0') + Cell(61660, 'XC0B', '2') + Cell(61660, 'XC0B', '02') + Cell(61660, 'XC0B', '-') + Cell(61660, 'XC0U', '1') + Cell(61660, 'XC0U', '22') + Cell(61660, 'XC0U', '0') + Cell(61660, 'XC0U', '2'));
        Observer.Expect('cells', 'XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A!120,n2@!20,B!220,n2@~L28~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0B.0=10,A,@~L9~ph10/0 qP10A/0;;XC0B.2=10,A!120,n2@~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0B.02=10,A,@!20,B!220,n2@~L22~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.-=~L3~pP0/0;;XC0U.1=10,A,110,n1@~L15~ph10/0 qc110/10 x0 P10A/110n1;;XC0U.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0U.0=10,A,@~L9~ph10/0 qP10A/0;;XC0U.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XC0U', '02') + Cell(61660, 'XC0U', '-') + Cell(61660, 'XC1S', '1') + Cell(61660, 'XC1S', '22') + Cell(61660, 'XC1S', '0') + Cell(61660, 'XC1S', '2') + Cell(61660, 'XC1S', '02') + Cell(61660, 'XC1S', '-') + Cell(61660, 'XC1B', '1') + Cell(61660, 'XC1B', '22'));
        Observer.Expect('cells', 'XC0U.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0U.-=~L3~pP0/0;;XC1S.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A,110!120,n2@!20,B,210!220,n2@~L36~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A,@~L9~ph10/0 qP10A/0;;XC1S.2=10,A,110!120,n2@~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1S.02=10,A,@!20,B,210!220,n2@~L26~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.-=~L3~pP0/0;;XC1B.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A,110!120,n2@!20,B,210!220,n2@~L36~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XC1B', '0') + Cell(61660, 'XC1B', '2') + Cell(61660, 'XC1B', '02') + Cell(61660, 'XC1B', '-') + Cell(61660, 'XC1U', '1') + Cell(61660, 'XC1U', '22') + Cell(61660, 'XC1U', '0') + Cell(61660, 'XC1U', '2') + Cell(61660, 'XC1U', '02') + Cell(61660, 'XC1U', '-'));
        Observer.Expect('cells', 'XC1B.0=10,A,@~L9~ph10/0 qP10A/0;;XC1B.2=10,A,110!120,n2@~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1B.02=10,A,@!20,B,210!220,n2@~L26~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.-=~L3~pP0/0;;XC1U.1=10,A,110,n1@~L15~ph10/0 qc110/10 x1 P10A/110n1;;XC1U.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1U.0=10,A,@~L9~ph10/0 qP10A/0;;XC1U.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1U.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1U.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XCAS', '1') + Cell(61660, 'XCAS', '22') + Cell(61660, 'XCAS', '0') + Cell(61660, 'XCAS', '2') + Cell(61660, 'XCAS', '02') + Cell(61660, 'XCAS', '-') + Cell(61660, 'XCAB', '1') + Cell(61660, 'XCAB', '22') + Cell(61660, 'XCAB', '0') + Cell(61660, 'XCAB', '2'));
        Observer.Expect('cells', 'XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A!120,n2@!20,B!220,n2@~L28~ph10/0 qc110/10 x0 x1 c120/10 h20/120 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A,@~L9~ph10/0 qP10A/0;;XCAS.2=10,A!120,n2@~L15~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAS.02=10,A,@!20,B!220,n2@~L22~ph10/0 qh20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.-=~L3~pP0/0;;XCAB.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XCAB.22=10,A!120,n2@!20,B!220,n2@~L28~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XCAB.0=10,A,@~L9~ph10/0 qP10A/0;;XCAB.2=10,A!120,n2@~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVT_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61660, 'XCAB', '02') + Cell(61660, 'XCAB', '-') + Cell(61660, 'XCAU', '1') + Cell(61660, 'XCAU', '22') + Cell(61660, 'XCAU', '0') + Cell(61660, 'XCAU', '2') + Cell(61660, 'XCAU', '02') + Cell(61660, 'XCAU', '-'));
        Observer.Expect('cells', 'XCAB.02=10,A,@!20,B!220,n2@~L22~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.-=~L3~pP0/0;;XCAU.1=10,A,110,n1@~L15~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAU.22=10,A,110,n1!120,n2@!20,B,210,n1!220,n2@~L42~ph10/0 qc110/10 x0 x1 c120/10 h20/120 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAU.0=10,A,@~L9~ph10/0 qP10A/0;;XCAU.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAU.02=10,A,@!20,B,210,n1!220,n2@~L29~ph10/0 qh20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAU.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8ONEVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61661, 'XH0S', '0') + Cell(61661, 'XH0S', '00') + Cell(61661, 'XH0S', '000') + Cell(61661, 'XH0B', '0') + Cell(61661, 'XH0B', '00') + Cell(61661, 'XH0B', '000') + Cell(61661, 'XH0Q', '0') + Cell(61661, 'XH0Q', '00') + Cell(61661, 'XH0Q', '000') + Cell(61661, 'XH1S', '0'));
        Observer.Expect('cells', 'XH0S.0=A~L4~ph10/0 x0 P10A/0;;XH0S.00=A,20,B~L9~ph10/0 x0 h20/0 P20B/0;;XH0S.000=A,20,B,30,C~L14~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.00=,20,B~L8~ph10/0 x0 h20/0 P20B/0;;XH0B.000=,20,B,30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.00=~L3~ph10/0 x0 ;;XH0Q.000=~L3~ph10/0 x0 ;;XH1S.0=10~L5~ph10/0 x1 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8ONEVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61661, 'XH1S', '00') + Cell(61661, 'XH1S', '000') + Cell(61661, 'XH1B', '0') + Cell(61661, 'XH1B', '00') + Cell(61661, 'XH1B', '000') + Cell(61661, 'XH1Q', '0') + Cell(61661, 'XH1Q', '00') + Cell(61661, 'XH1Q', '000') + Cell(61661, 'XHAS', '0') + Cell(61661, 'XHAS', '00'));
        Observer.Expect('cells', 'XH1S.00=10,20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1S.000=10,20,B,30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.00=10,20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1B.000=10,20,B,30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.00=10~L5~ph10/0 x1 ;;XH1Q.000=10~L5~ph10/0 x1 ;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=,20,B~L8~ph10/0 x0 x1 h20/0 P20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8ONEVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61661, 'XHAS', '000') + Cell(61661, 'XHAB', '0') + Cell(61661, 'XHAB', '00') + Cell(61661, 'XHAB', '000') + Cell(61661, 'XHAQ', '0') + Cell(61661, 'XHAQ', '00') + Cell(61661, 'XHAQ', '000'));
        Observer.Expect('cells', 'XHAS.000=,20,B,30,C~L13~ph10/0 x0 x1 h20/0 h30/0 P30C/0;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.00=,20,B~L8~ph10/0 x0 h20/0 P20B/0;;XHAB.000=,20,B,30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XHAQ.0=~L3~ph10/0 x0 ;;XHAQ.00=~L3~ph10/0 x0 ;;XHAQ.000=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8ONEVT_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61662, 'XH0S', '0') + Cell(61662, 'XH0S', '00') + Cell(61662, 'XH0S', '000') + Cell(61662, 'XH0B', '0') + Cell(61662, 'XH0B', '00') + Cell(61662, 'XH0B', '000') + Cell(61662, 'XH0Q', '0') + Cell(61662, 'XH0Q', '00') + Cell(61662, 'XH0Q', '000') + Cell(61662, 'XH1S', '0'));
        Observer.Expect('cells', 'XH0S.0=A~L4~ph10/0 x0 P10A/0;;XH0S.00=A,20,B~L9~ph10/0 x0 h20/0 P20B/0;;XH0S.000=A,20,B,30,C~L14~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.00=,20,B~L8~ph10/0 x0 h20/0 P20B/0;;XH0B.000=,20,B,30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.00=~L3~ph10/0 x0 ;;XH0Q.000=~L3~ph10/0 x0 ;;XH1S.0=10~L5~ph10/0 x1 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8ONEVT_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61662, 'XH1S', '00') + Cell(61662, 'XH1S', '000') + Cell(61662, 'XH1B', '0') + Cell(61662, 'XH1B', '00') + Cell(61662, 'XH1B', '000') + Cell(61662, 'XH1Q', '0') + Cell(61662, 'XH1Q', '00') + Cell(61662, 'XH1Q', '000') + Cell(61662, 'XHAS', '0') + Cell(61662, 'XHAS', '00'));
        Observer.Expect('cells', 'XH1S.00=10,20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1S.000=10,20,B,30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.00=10,20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1B.000=10,20,B,30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.00=10~L5~ph10/0 x1 ;;XH1Q.000=10~L5~ph10/0 x1 ;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=,20,B~L8~ph10/0 x0 x1 h20/0 P20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8ONEVT_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61662, 'XHAS', '000') + Cell(61662, 'XHAB', '0') + Cell(61662, 'XHAB', '00') + Cell(61662, 'XHAB', '000') + Cell(61662, 'XHAQ', '0') + Cell(61662, 'XHAQ', '00') + Cell(61662, 'XHAQ', '000'));
        Observer.Expect('cells', 'XHAS.000=,20,B,30,C~L13~ph10/0 x0 x1 h20/0 h30/0 P30C/0;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.00=,20,B~L8~ph10/0 x0 h20/0 P20B/0;;XHAB.000=,20,B,30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XHAQ.0=~L3~ph10/0 x0 ;;XHAQ.00=~L3~ph10/0 x0 ;;XHAQ.000=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XH0S', '1') + Cell(61663, 'XH0S', '22') + Cell(61663, 'XH0S', '0') + Cell(61663, 'XH0S', '2') + Cell(61663, 'XH0S', '02') + Cell(61663, 'XH0S', '-') + Cell(61663, 'XH0B', '1') + Cell(61663, 'XH0B', '22') + Cell(61663, 'XH0B', '0') + Cell(61663, 'XH0B', '2'));
        Observer.Expect('cells', 'XH0S.1=A@110,n1~L11~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A,20,B@110,n1,120,n2,210,n1,220,n2~L37~ph10/0 x0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XH0S.0=A@~L5~ph10/0 x0 qP10A/0;;XH0S.2=A@110,n1,120,n2~L18~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0S.02=A,20,B@210,n1,220,n2~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0S.-=@~L4~pqP0/0;;XH0B.1=@110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XH0B.22=,20,B@110,n1,120,n2,210,n1,220,n2~L36~ph10/0 x0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XH0B.0=@~L4~ph10/0 x0 qP10A/0;;XH0B.2=@110,n1,120,n2~L17~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XH0B', '02') + Cell(61663, 'XH0B', '-') + Cell(61663, 'XH0Q', '1') + Cell(61663, 'XH0Q', '22') + Cell(61663, 'XH0Q', '0') + Cell(61663, 'XH0Q', '2') + Cell(61663, 'XH0Q', '02') + Cell(61663, 'XH0Q', '-') + Cell(61663, 'XH1S', '1') + Cell(61663, 'XH1S', '22'));
        Observer.Expect('cells', 'XH0B.02=,20,B@210,n1,220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.-=@~L4~pqP0/0;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH0Q.02=~L3~ph10/0 x0 ;;XH0Q.-=@~L4~pqP0/0;;XH1S.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10,20,B@110,n1,120,n2,210,n1,220,n2~L38~ph10/0 x1 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XH1S', '0') + Cell(61663, 'XH1S', '2') + Cell(61663, 'XH1S', '02') + Cell(61663, 'XH1S', '-') + Cell(61663, 'XH1B', '1') + Cell(61663, 'XH1B', '22') + Cell(61663, 'XH1B', '0') + Cell(61663, 'XH1B', '2') + Cell(61663, 'XH1B', '02') + Cell(61663, 'XH1B', '-'));
        Observer.Expect('cells', 'XH1S.0=10@~L6~ph10/0 x1 qP10A/0;;XH1S.2=10@110,n1,120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1S.02=10,20,B@210,n1,220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1S.-=@~L4~pqP0/0;;XH1B.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1B.22=10,20,B@110,n1,120,n2,210,n1,220,n2~L38~ph10/0 x1 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XH1B.0=10@~L6~ph10/0 x1 qP10A/0;;XH1B.2=10@110,n1,120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1B.02=10,20,B@210,n1,220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XH1Q', '1') + Cell(61663, 'XH1Q', '22') + Cell(61663, 'XH1Q', '0') + Cell(61663, 'XH1Q', '2') + Cell(61663, 'XH1Q', '02') + Cell(61663, 'XH1Q', '-') + Cell(61663, 'XHAS', '1') + Cell(61663, 'XHAS', '22') + Cell(61663, 'XHAS', '0') + Cell(61663, 'XHAS', '2'));
        Observer.Expect('cells', 'XH1Q.1=10~L5~ph10/0 x1 ;;XH1Q.22=10~L5~ph10/0 x1 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.2=10~L5~ph10/0 x1 ;;XH1Q.02=10~L5~ph10/0 x1 ;;XH1Q.-=@~L4~pqP0/0;;XHAS.1=@110,n1~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=,20,B@110,n1,120,n2,210,n1,220,n2~L36~ph10/0 x0 x1 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=@110,n1,120,n2~L17~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XHAS', '02') + Cell(61663, 'XHAS', '-') + Cell(61663, 'XHAB', '1') + Cell(61663, 'XHAB', '22') + Cell(61663, 'XHAB', '0') + Cell(61663, 'XHAB', '2') + Cell(61663, 'XHAB', '02') + Cell(61663, 'XHAB', '-') + Cell(61663, 'XHAQ', '1') + Cell(61663, 'XHAQ', '22'));
        Observer.Expect('cells', 'XHAS.02=,20,B@210,n1,220,n2~L22~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.-=@~L4~pqP0/0;;XHAB.1=@110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XHAB.22=,20,B@110,n1,120,n2,210,n1,220,n2~L36~ph10/0 x0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XHAB.0=@~L4~ph10/0 x0 qP10A/0;;XHAB.2=@110,n1,120,n2~L17~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XHAB.02=,20,B@210,n1,220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.-=@~L4~pqP0/0;;XHAQ.1=~L3~ph10/0 x0 ;;XHAQ.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XHAQ', '0') + Cell(61663, 'XHAQ', '2') + Cell(61663, 'XHAQ', '02') + Cell(61663, 'XHAQ', '-') + Cell(61663, 'XC0S', '1') + Cell(61663, 'XC0S', '22') + Cell(61663, 'XC0S', '0') + Cell(61663, 'XC0S', '2') + Cell(61663, 'XC0S', '02') + Cell(61663, 'XC0S', '-'));
        Observer.Expect('cells', 'XHAQ.0=~L3~ph10/0 x0 ;;XHAQ.2=~L3~ph10/0 x0 ;;XHAQ.02=~L3~ph10/0 x0 ;;XHAQ.-=@~L4~pqP0/0;;XC0S.1=10,A@n1~L10~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A,20,B@n1,120,n2,n1,220,n2~L32~ph10/0 h20/0 qc110/20 x0 c120/20 c210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A@~L8~ph10/0 qP10A/0;;XC0S.2=10,A@n1,120,n2~L17~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0S.02=10,A,20,B@n1,220,n2~L22~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XC0B', '1') + Cell(61663, 'XC0B', '22') + Cell(61663, 'XC0B', '0') + Cell(61663, 'XC0B', '2') + Cell(61663, 'XC0B', '02') + Cell(61663, 'XC0B', '-') + Cell(61663, 'XC0Q', '1') + Cell(61663, 'XC0Q', '22') + Cell(61663, 'XC0Q', '0') + Cell(61663, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A,20,B@,120,n2,220,n2~L27~ph10/0 h20/0 qc110/20 x0 c120/20 c210/20 x0 c220/20 P20B/220n2;;XC0B.0=10,A@~L8~ph10/0 qP10A/0;;XC0B.2=10,A@,120,n2~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0B.02=10,A,20,B@,220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.-=@~L4~pqP0/0;;XC0Q.1=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.22=10,A,20,B~L12~ph10/0 h20/0 qc110/20 x0 ;;XC0Q.0=10,A@~L8~ph10/0 qP10A/0;;XC0Q.2=10,A~L7~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XC0Q', '02') + Cell(61663, 'XC0Q', '-') + Cell(61663, 'XC1S', '1') + Cell(61663, 'XC1S', '22') + Cell(61663, 'XC1S', '0') + Cell(61663, 'XC1S', '2') + Cell(61663, 'XC1S', '02') + Cell(61663, 'XC1S', '-') + Cell(61663, 'XC1B', '1') + Cell(61663, 'XC1B', '22'));
        Observer.Expect('cells', 'XC0Q.02=10,A,20,B~L12~ph10/0 h20/0 qc210/20 x0 ;;XC0Q.-=@~L4~pqP0/0;;XC1S.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A,20,B@110,120,n2,210,220,n2~L34~ph10/0 h20/0 qc110/20 x1 c120/20 c210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A@~L8~ph10/0 qP10A/0;;XC1S.2=10,A@110,120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1S.02=10,A,20,B@210,220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.-=@~L4~pqP0/0;;XC1B.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A,20,B@110,120,n2,210,220,n2~L34~ph10/0 h20/0 qc110/20 x1 c120/20 c210/20 x1 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XC1B', '0') + Cell(61663, 'XC1B', '2') + Cell(61663, 'XC1B', '02') + Cell(61663, 'XC1B', '-') + Cell(61663, 'XC1Q', '1') + Cell(61663, 'XC1Q', '22') + Cell(61663, 'XC1Q', '0') + Cell(61663, 'XC1Q', '2') + Cell(61663, 'XC1Q', '02') + Cell(61663, 'XC1Q', '-'));
        Observer.Expect('cells', 'XC1B.0=10,A@~L8~ph10/0 qP10A/0;;XC1B.2=10,A@110,120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1B.02=10,A,20,B@210,220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.-=@~L4~pqP0/0;;XC1Q.1=10,A@110~L11~ph10/0 qc110/10 x1 ;;XC1Q.22=10,A,20,B@110~L16~ph10/0 h20/0 qc110/20 x1 ;;XC1Q.0=10,A@~L8~ph10/0 qP10A/0;;XC1Q.2=10,A@110~L11~ph10/0 qc110/10 x1 ;;XC1Q.02=10,A,20,B@210~L16~ph10/0 h20/0 qc210/20 x1 ;;XC1Q.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XCAS', '1') + Cell(61663, 'XCAS', '22') + Cell(61663, 'XCAS', '0') + Cell(61663, 'XCAS', '2') + Cell(61663, 'XCAS', '02') + Cell(61663, 'XCAS', '-') + Cell(61663, 'XCAB', '1') + Cell(61663, 'XCAB', '22') + Cell(61663, 'XCAB', '0') + Cell(61663, 'XCAB', '2'));
        Observer.Expect('cells', 'XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A,20,B@,120,n2,220,n2~L27~ph10/0 h20/0 qc110/20 x0 x1 c120/20 c210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A@~L8~ph10/0 qP10A/0;;XCAS.2=10,A@,120,n2~L15~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAS.02=10,A,20,B@,220,n2~L20~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.-=@~L4~pqP0/0;;XCAB.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XCAB.22=10,A,20,B@,120,n2,220,n2~L27~ph10/0 h20/0 qc110/20 x0 c120/20 c210/20 x0 c220/20 P20B/220n2;;XCAB.0=10,A@~L8~ph10/0 qP10A/0;;XCAB.2=10,A@,120,n2~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8SNVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61663, 'XCAB', '02') + Cell(61663, 'XCAB', '-') + Cell(61663, 'XCAQ', '1') + Cell(61663, 'XCAQ', '22') + Cell(61663, 'XCAQ', '0') + Cell(61663, 'XCAQ', '2') + Cell(61663, 'XCAQ', '02') + Cell(61663, 'XCAQ', '-'));
        Observer.Expect('cells', 'XCAB.02=10,A,20,B@,220,n2~L20~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.-=@~L4~pqP0/0;;XCAQ.1=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.22=10,A,20,B~L12~ph10/0 h20/0 qc110/20 x0 ;;XCAQ.0=10,A@~L8~ph10/0 qP10A/0;;XCAQ.2=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.02=10,A,20,B~L12~ph10/0 h20/0 qc210/20 x0 ;;XCAQ.-=@~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XH0S', '1') + Cell(61664, 'XH0S', '22') + Cell(61664, 'XH0S', '0') + Cell(61664, 'XH0S', '2') + Cell(61664, 'XH0S', '02') + Cell(61664, 'XH0S', '-') + Cell(61664, 'XH0B', '1') + Cell(61664, 'XH0B', '22') + Cell(61664, 'XH0B', '0') + Cell(61664, 'XH0B', '2'));
        Observer.Expect('cells', 'XH0S.1=A,110,n1@~L12~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A,110,n1,120,n2@,20,B,210,n1,220,n2@~L39~ph10/0 x0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH0S.0=A@~L5~ph10/0 x0 qP10A/0;;XH0S.2=A,110,n1,120,n2@~L19~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0S.02=A@,20,B,210,n1,220,n2@~L25~ph10/0 x0 qh20/0 qc210/20 c220/20 P20B/220n2;;XH0S.-=~L3~pP0/0;;XH0B.1=~L3~ph10/0 x0 P10A/0;;XH0B.22=,20,B,210,n1,220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.2=~L3~ph10/0 x0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XH0B', '02') + Cell(61664, 'XH0B', '-') + Cell(61664, 'XH0Q', '1') + Cell(61664, 'XH0Q', '22') + Cell(61664, 'XH0Q', '0') + Cell(61664, 'XH0Q', '2') + Cell(61664, 'XH0Q', '02') + Cell(61664, 'XH0Q', '-') + Cell(61664, 'XH1S', '1') + Cell(61664, 'XH1S', '22'));
        Observer.Expect('cells', 'XH0B.02=,20,B,210,n1,220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.-=~L3~pP0/0;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH0Q.02=~L3~ph10/0 x0 ;;XH0Q.-=~L3~pP0/0;;XH1S.1=10,110,n1@~L13~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10,110,n1,120,n2@,20,B,210,n1,220,n2@~L40~ph10/0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XH1S', '0') + Cell(61664, 'XH1S', '2') + Cell(61664, 'XH1S', '02') + Cell(61664, 'XH1S', '-') + Cell(61664, 'XH1B', '1') + Cell(61664, 'XH1B', '22') + Cell(61664, 'XH1B', '0') + Cell(61664, 'XH1B', '2') + Cell(61664, 'XH1B', '02') + Cell(61664, 'XH1B', '-'));
        Observer.Expect('cells', 'XH1S.0=10@~L6~ph10/0 x1 qP10A/0;;XH1S.2=10,110,n1,120,n2@~L20~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1S.02=10@,20,B,210,n1,220,n2@~L26~ph10/0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XH1S.-=~L3~pP0/0;;XH1B.1=10~L5~ph10/0 x1 P10A/0;;XH1B.22=10,20,B,210,n1,220,n2@~L25~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.2=10~L5~ph10/0 x1 P10A/0;;XH1B.02=10,20,B,210,n1,220,n2@~L25~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XH1Q', '1') + Cell(61664, 'XH1Q', '22') + Cell(61664, 'XH1Q', '0') + Cell(61664, 'XH1Q', '2') + Cell(61664, 'XH1Q', '02') + Cell(61664, 'XH1Q', '-') + Cell(61664, 'XHAS', '1') + Cell(61664, 'XHAS', '22') + Cell(61664, 'XHAS', '0') + Cell(61664, 'XHAS', '2'));
        Observer.Expect('cells', 'XH1Q.1=10~L5~ph10/0 x1 ;;XH1Q.22=10~L5~ph10/0 x1 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.2=10~L5~ph10/0 x1 ;;XH1Q.02=10~L5~ph10/0 x1 ;;XH1Q.-=~L3~pP0/0;;XHAS.1=110,n1@~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=110,n1,120,n2@,20,B,210,n1,220,n2@~L37~ph10/0 x0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=110,n1,120,n2@~L17~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XHAS', '02') + Cell(61664, 'XHAS', '-') + Cell(61664, 'XHAB', '1') + Cell(61664, 'XHAB', '22') + Cell(61664, 'XHAB', '0') + Cell(61664, 'XHAB', '2') + Cell(61664, 'XHAB', '02') + Cell(61664, 'XHAB', '-') + Cell(61664, 'XHAQ', '1') + Cell(61664, 'XHAQ', '22'));
        Observer.Expect('cells', 'XHAS.02=@,20,B,210,n1,220,n2@~L24~ph10/0 x0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XHAS.-=~L3~pP0/0;;XHAB.1=~L3~ph10/0 x0 P10A/0;;XHAB.22=,20,B,210,n1,220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.2=~L3~ph10/0 x0 P10A/0;;XHAB.02=,20,B,210,n1,220,n2@~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.-=~L3~pP0/0;;XHAQ.1=~L3~ph10/0 x0 ;;XHAQ.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XHAQ', '0') + Cell(61664, 'XHAQ', '2') + Cell(61664, 'XHAQ', '02') + Cell(61664, 'XHAQ', '-') + Cell(61664, 'XC0S', '1') + Cell(61664, 'XC0S', '22') + Cell(61664, 'XC0S', '0') + Cell(61664, 'XC0S', '2') + Cell(61664, 'XC0S', '02') + Cell(61664, 'XC0S', '-'));
        Observer.Expect('cells', 'XHAQ.0=~L3~ph10/0 x0 ;;XHAQ.2=~L3~ph10/0 x0 ;;XHAQ.02=~L3~ph10/0 x0 ;;XHAQ.-=~L3~pP0/0;;XC0S.1=10,A,n1@~L11~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A,n1,120,n2@,20,B,n1,220,n2@~L34~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A@~L8~ph10/0 qP10A/0;;XC0S.2=10,A,n1,120,n2@~L18~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0S.02=10,A@,20,B,n1,220,n2@~L24~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XC0B', '1') + Cell(61664, 'XC0B', '22') + Cell(61664, 'XC0B', '0') + Cell(61664, 'XC0B', '2') + Cell(61664, 'XC0B', '02') + Cell(61664, 'XC0B', '-') + Cell(61664, 'XC0Q', '1') + Cell(61664, 'XC0Q', '22') + Cell(61664, 'XC0Q', '0') + Cell(61664, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A,120,n2@,20,B,220,n2@~L28~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0B.0=10,A@~L8~ph10/0 qP10A/0;;XC0B.2=10,A,120,n2@~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0B.02=10,A@,20,B,220,n2@~L21~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.-=~L3~pP0/0;;XC0Q.1=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.22=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.0=10,A@~L8~ph10/0 qP10A/0;;XC0Q.2=10,A~L7~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XC0Q', '02') + Cell(61664, 'XC0Q', '-') + Cell(61664, 'XC1S', '1') + Cell(61664, 'XC1S', '22') + Cell(61664, 'XC1S', '0') + Cell(61664, 'XC1S', '2') + Cell(61664, 'XC1S', '02') + Cell(61664, 'XC1S', '-') + Cell(61664, 'XC1B', '1') + Cell(61664, 'XC1B', '22'));
        Observer.Expect('cells', 'XC0Q.02=10,A@,20,B~L13~ph10/0 qh20/0 qc210/20 x0 ;;XC0Q.-=~L3~pP0/0;;XC1S.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A,110,120,n2@,20,B,210,220,n2@~L36~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A@~L8~ph10/0 qP10A/0;;XC1S.2=10,A,110,120,n2@~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1S.02=10,A@,20,B,210,220,n2@~L25~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.-=~L3~pP0/0;;XC1B.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A,110,120,n2@,20,B,210,220,n2@~L36~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XC1B', '0') + Cell(61664, 'XC1B', '2') + Cell(61664, 'XC1B', '02') + Cell(61664, 'XC1B', '-') + Cell(61664, 'XC1Q', '1') + Cell(61664, 'XC1Q', '22') + Cell(61664, 'XC1Q', '0') + Cell(61664, 'XC1Q', '2') + Cell(61664, 'XC1Q', '02') + Cell(61664, 'XC1Q', '-'));
        Observer.Expect('cells', 'XC1B.0=10,A@~L8~ph10/0 qP10A/0;;XC1B.2=10,A,110,120,n2@~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1B.02=10,A@,20,B,210,220,n2@~L25~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.-=~L3~pP0/0;;XC1Q.1=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.22=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.0=10,A@~L8~ph10/0 qP10A/0;;XC1Q.2=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.02=10,A@,20,B,210~L17~ph10/0 qh20/0 qc210/20 x1 ;;XC1Q.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XCAS', '1') + Cell(61664, 'XCAS', '22') + Cell(61664, 'XCAS', '0') + Cell(61664, 'XCAS', '2') + Cell(61664, 'XCAS', '02') + Cell(61664, 'XCAS', '-') + Cell(61664, 'XCAB', '1') + Cell(61664, 'XCAB', '22') + Cell(61664, 'XCAB', '0') + Cell(61664, 'XCAB', '2'));
        Observer.Expect('cells', 'XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A,120,n2@,20,B,220,n2@~L28~ph10/0 qc110/10 x0 x1 c120/10 h20/120 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A@~L8~ph10/0 qP10A/0;;XCAS.2=10,A,120,n2@~L15~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAS.02=10,A@,20,B,220,n2@~L21~ph10/0 qh20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.-=~L3~pP0/0;;XCAB.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XCAB.22=10,A,120,n2@,20,B,220,n2@~L28~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XCAB.0=10,A@~L8~ph10/0 qP10A/0;;XCAB.2=10,A,120,n2@~L15~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S8NLVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61664, 'XCAB', '02') + Cell(61664, 'XCAB', '-') + Cell(61664, 'XCAQ', '1') + Cell(61664, 'XCAQ', '22') + Cell(61664, 'XCAQ', '0') + Cell(61664, 'XCAQ', '2') + Cell(61664, 'XCAQ', '02') + Cell(61664, 'XCAQ', '-'));
        Observer.Expect('cells', 'XCAB.02=10,A@,20,B,220,n2@~L21~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.-=~L3~pP0/0;;XCAQ.1=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.22=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.0=10,A@~L8~ph10/0 qP10A/0;;XCAQ.2=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.02=10,A@,20,B~L13~ph10/0 qh20/0 qc210/20 x0 ;;XCAQ.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9ONEVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61665, 'XH0S', '0') + Cell(61665, 'XH0S', '00') + Cell(61665, 'XH0S', '000') + Cell(61665, 'XH0B', '0') + Cell(61665, 'XH0B', '00') + Cell(61665, 'XH0B', '000') + Cell(61665, 'XH0Q', '0') + Cell(61665, 'XH0Q', '00') + Cell(61665, 'XH0Q', '000') + Cell(61665, 'XH1S', '0'));
        Observer.Expect('cells', 'XH0S.0=A~L4~ph10/0 x0 P10A/0;;XH0S.00=A!20,B~L9~ph10/0 x0 h20/0 P20B/0;;XH0S.000=A!20,B!30,C~L14~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.00=!20,B~L8~ph10/0 x0 h20/0 P20B/0;;XH0B.000=!20,B!30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.00=~L3~ph10/0 x0 ;;XH0Q.000=~L3~ph10/0 x0 ;;XH1S.0=10~L5~ph10/0 x1 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9ONEVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61665, 'XH1S', '00') + Cell(61665, 'XH1S', '000') + Cell(61665, 'XH1B', '0') + Cell(61665, 'XH1B', '00') + Cell(61665, 'XH1B', '000') + Cell(61665, 'XH1Q', '0') + Cell(61665, 'XH1Q', '00') + Cell(61665, 'XH1Q', '000') + Cell(61665, 'XHAS', '0') + Cell(61665, 'XHAS', '00'));
        Observer.Expect('cells', 'XH1S.00=10!20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1S.000=10!20,B!30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.00=10!20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1B.000=10!20,B!30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.00=10~L5~ph10/0 x1 ;;XH1Q.000=10~L5~ph10/0 x1 ;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=!20,B~L8~ph10/0 x0 x1 h20/0 P20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9ONEVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61665, 'XHAS', '000') + Cell(61665, 'XHAB', '0') + Cell(61665, 'XHAB', '00') + Cell(61665, 'XHAB', '000') + Cell(61665, 'XHAQ', '0') + Cell(61665, 'XHAQ', '00') + Cell(61665, 'XHAQ', '000'));
        Observer.Expect('cells', 'XHAS.000=!20,B!30,C~L13~ph10/0 x0 x1 h20/0 h30/0 P30C/0;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.00=!20,B~L8~ph10/0 x0 h20/0 P20B/0;;XHAB.000=!20,B!30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XHAQ.0=~L3~ph10/0 x0 ;;XHAQ.00=~L3~ph10/0 x0 ;;XHAQ.000=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9ONEVT_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61666, 'XH0S', '0') + Cell(61666, 'XH0S', '00') + Cell(61666, 'XH0S', '000') + Cell(61666, 'XH0B', '0') + Cell(61666, 'XH0B', '00') + Cell(61666, 'XH0B', '000') + Cell(61666, 'XH0Q', '0') + Cell(61666, 'XH0Q', '00') + Cell(61666, 'XH0Q', '000') + Cell(61666, 'XH1S', '0'));
        Observer.Expect('cells', 'XH0S.0=A~L4~ph10/0 x0 P10A/0;;XH0S.00=A!20,B~L9~ph10/0 x0 h20/0 P20B/0;;XH0S.000=A!20,B!30,C~L14~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.00=!20,B~L8~ph10/0 x0 h20/0 P20B/0;;XH0B.000=!20,B!30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.00=~L3~ph10/0 x0 ;;XH0Q.000=~L3~ph10/0 x0 ;;XH1S.0=10~L5~ph10/0 x1 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9ONEVT_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61666, 'XH1S', '00') + Cell(61666, 'XH1S', '000') + Cell(61666, 'XH1B', '0') + Cell(61666, 'XH1B', '00') + Cell(61666, 'XH1B', '000') + Cell(61666, 'XH1Q', '0') + Cell(61666, 'XH1Q', '00') + Cell(61666, 'XH1Q', '000') + Cell(61666, 'XHAS', '0') + Cell(61666, 'XHAS', '00'));
        Observer.Expect('cells', 'XH1S.00=10!20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1S.000=10!20,B!30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.00=10!20,B~L10~ph10/0 x1 h20/0 P20B/0;;XH1B.000=10!20,B!30,C~L15~ph10/0 x1 h20/0 h30/0 P30C/0;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.00=10~L5~ph10/0 x1 ;;XH1Q.000=10~L5~ph10/0 x1 ;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=!20,B~L8~ph10/0 x0 x1 h20/0 P20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9ONEVT_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61666, 'XHAS', '000') + Cell(61666, 'XHAB', '0') + Cell(61666, 'XHAB', '00') + Cell(61666, 'XHAB', '000') + Cell(61666, 'XHAQ', '0') + Cell(61666, 'XHAQ', '00') + Cell(61666, 'XHAQ', '000'));
        Observer.Expect('cells', 'XHAS.000=!20,B!30,C~L13~ph10/0 x0 x1 h20/0 h30/0 P30C/0;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.00=!20,B~L8~ph10/0 x0 h20/0 P20B/0;;XHAB.000=!20,B!30,C~L13~ph10/0 x0 h20/0 h30/0 P30C/0;;XHAQ.0=~L3~ph10/0 x0 ;;XHAQ.00=~L3~ph10/0 x0 ;;XHAQ.000=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XH0S', '1') + Cell(61667, 'XH0S', '22') + Cell(61667, 'XH0S', '0') + Cell(61667, 'XH0S', '2') + Cell(61667, 'XH0S', '02') + Cell(61667, 'XH0S', '-') + Cell(61667, 'XH0B', '1') + Cell(61667, 'XH0B', '22') + Cell(61667, 'XH0B', '0') + Cell(61667, 'XH0B', '2'));
        Observer.Expect('cells', 'XH0S.1=A,110,n1~L11~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A!20,B,110,n1!120,n2!210,n1!220,n2~L37~ph10/0 x0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XH0S.0=A,~L5~ph10/0 x0 qP10A/0;;XH0S.2=A,110,n1!120,n2~L18~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0S.02=A!20,B,210,n1!220,n2~L23~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0S.-=,~L4~pqP0/0;;XH0B.1=,110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XH0B.22=!20,B,110,n1!120,n2!210,n1!220,n2~L36~ph10/0 x0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XH0B.0=,~L4~ph10/0 x0 qP10A/0;;XH0B.2=,110,n1!120,n2~L17~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XH0B', '02') + Cell(61667, 'XH0B', '-') + Cell(61667, 'XH0Q', '1') + Cell(61667, 'XH0Q', '22') + Cell(61667, 'XH0Q', '0') + Cell(61667, 'XH0Q', '2') + Cell(61667, 'XH0Q', '02') + Cell(61667, 'XH0Q', '-') + Cell(61667, 'XH1S', '1') + Cell(61667, 'XH1S', '22'));
        Observer.Expect('cells', 'XH0B.02=!20,B,210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.-=,~L4~pqP0/0;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH0Q.02=~L3~ph10/0 x0 ;;XH0Q.-=,~L4~pqP0/0;;XH1S.1=10,110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10!20,B,110,n1!120,n2!210,n1!220,n2~L38~ph10/0 x1 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XH1S', '0') + Cell(61667, 'XH1S', '2') + Cell(61667, 'XH1S', '02') + Cell(61667, 'XH1S', '-') + Cell(61667, 'XH1B', '1') + Cell(61667, 'XH1B', '22') + Cell(61667, 'XH1B', '0') + Cell(61667, 'XH1B', '2') + Cell(61667, 'XH1B', '02') + Cell(61667, 'XH1B', '-'));
        Observer.Expect('cells', 'XH1S.0=10,~L6~ph10/0 x1 qP10A/0;;XH1S.2=10,110,n1!120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1S.02=10!20,B,210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1S.-=,~L4~pqP0/0;;XH1B.1=10,110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1B.22=10!20,B,110,n1!120,n2!210,n1!220,n2~L38~ph10/0 x1 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XH1B.0=10,~L6~ph10/0 x1 qP10A/0;;XH1B.2=10,110,n1!120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1B.02=10!20,B,210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.-=,~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XH1Q', '1') + Cell(61667, 'XH1Q', '22') + Cell(61667, 'XH1Q', '0') + Cell(61667, 'XH1Q', '2') + Cell(61667, 'XH1Q', '02') + Cell(61667, 'XH1Q', '-') + Cell(61667, 'XHAS', '1') + Cell(61667, 'XHAS', '22') + Cell(61667, 'XHAS', '0') + Cell(61667, 'XHAS', '2'));
        Observer.Expect('cells', 'XH1Q.1=10~L5~ph10/0 x1 ;;XH1Q.22=10~L5~ph10/0 x1 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.2=10~L5~ph10/0 x1 ;;XH1Q.02=10~L5~ph10/0 x1 ;;XH1Q.-=,~L4~pqP0/0;;XHAS.1=,110,n1~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=!20,B,110,n1!120,n2!210,n1!220,n2~L36~ph10/0 x0 x1 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XHAS.0=,~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=,110,n1!120,n2~L17~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XHAS', '02') + Cell(61667, 'XHAS', '-') + Cell(61667, 'XHAB', '1') + Cell(61667, 'XHAB', '22') + Cell(61667, 'XHAB', '0') + Cell(61667, 'XHAB', '2') + Cell(61667, 'XHAB', '02') + Cell(61667, 'XHAB', '-') + Cell(61667, 'XHAQ', '1') + Cell(61667, 'XHAQ', '22'));
        Observer.Expect('cells', 'XHAS.02=!20,B,210,n1!220,n2~L22~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.-=,~L4~pqP0/0;;XHAB.1=,110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XHAB.22=!20,B,110,n1!120,n2!210,n1!220,n2~L36~ph10/0 x0 h20/0 qc110/20 c120/20 c210/20 c220/20 P20B/220n2;;XHAB.0=,~L4~ph10/0 x0 qP10A/0;;XHAB.2=,110,n1!120,n2~L17~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XHAB.02=!20,B,210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.-=,~L4~pqP0/0;;XHAQ.1=~L3~ph10/0 x0 ;;XHAQ.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XHAQ', '0') + Cell(61667, 'XHAQ', '2') + Cell(61667, 'XHAQ', '02') + Cell(61667, 'XHAQ', '-') + Cell(61667, 'XC0S', '1') + Cell(61667, 'XC0S', '22') + Cell(61667, 'XC0S', '0') + Cell(61667, 'XC0S', '2') + Cell(61667, 'XC0S', '02') + Cell(61667, 'XC0S', '-'));
        Observer.Expect('cells', 'XHAQ.0=~L3~ph10/0 x0 ;;XHAQ.2=~L3~ph10/0 x0 ;;XHAQ.02=~L3~ph10/0 x0 ;;XHAQ.-=,~L4~pqP0/0;;XC0S.1=10,A,n1~L10~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A!20,B,n1!120,n2!n1!220,n2~L32~ph10/0 h20/0 qc110/20 x0 c120/20 c210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A,~L8~ph10/0 qP10A/0;;XC0S.2=10,A,n1!120,n2~L17~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0S.02=10,A!20,B,n1!220,n2~L22~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.-=,~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XC0B', '1') + Cell(61667, 'XC0B', '22') + Cell(61667, 'XC0B', '0') + Cell(61667, 'XC0B', '2') + Cell(61667, 'XC0B', '02') + Cell(61667, 'XC0B', '-') + Cell(61667, 'XC0Q', '1') + Cell(61667, 'XC0Q', '22') + Cell(61667, 'XC0Q', '0') + Cell(61667, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.1=10,A~L7~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A!20,B!120,n2!!220,n2~L27~ph10/0 h20/0 qc110/20 x0 c120/20 c210/20 x0 c220/20 P20B/220n2;;XC0B.0=10,A,~L8~ph10/0 qP10A/0;;XC0B.2=10,A!120,n2~L14~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0B.02=10,A!20,B!220,n2~L19~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.-=,~L4~pqP0/0;;XC0Q.1=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.22=10,A!20,B~L12~ph10/0 h20/0 qc110/20 x0 ;;XC0Q.0=10,A,~L8~ph10/0 qP10A/0;;XC0Q.2=10,A~L7~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XC0Q', '02') + Cell(61667, 'XC0Q', '-') + Cell(61667, 'XC1S', '1') + Cell(61667, 'XC1S', '22') + Cell(61667, 'XC1S', '0') + Cell(61667, 'XC1S', '2') + Cell(61667, 'XC1S', '02') + Cell(61667, 'XC1S', '-') + Cell(61667, 'XC1B', '1') + Cell(61667, 'XC1B', '22'));
        Observer.Expect('cells', 'XC0Q.02=10,A!20,B~L12~ph10/0 h20/0 qc210/20 x0 ;;XC0Q.-=,~L4~pqP0/0;;XC1S.1=10,A,110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A!20,B,110!120,n2!210!220,n2~L34~ph10/0 h20/0 qc110/20 x1 c120/20 c210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A,~L8~ph10/0 qP10A/0;;XC1S.2=10,A,110!120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1S.02=10,A!20,B,210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.-=,~L4~pqP0/0;;XC1B.1=10,A,110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A!20,B,110!120,n2!210!220,n2~L34~ph10/0 h20/0 qc110/20 x1 c120/20 c210/20 x1 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XC1B', '0') + Cell(61667, 'XC1B', '2') + Cell(61667, 'XC1B', '02') + Cell(61667, 'XC1B', '-') + Cell(61667, 'XC1Q', '1') + Cell(61667, 'XC1Q', '22') + Cell(61667, 'XC1Q', '0') + Cell(61667, 'XC1Q', '2') + Cell(61667, 'XC1Q', '02') + Cell(61667, 'XC1Q', '-'));
        Observer.Expect('cells', 'XC1B.0=10,A,~L8~ph10/0 qP10A/0;;XC1B.2=10,A,110!120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1B.02=10,A!20,B,210!220,n2~L23~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.-=,~L4~pqP0/0;;XC1Q.1=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.22=10,A!20,B,110~L16~ph10/0 h20/0 qc110/20 x1 ;;XC1Q.0=10,A,~L8~ph10/0 qP10A/0;;XC1Q.2=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.02=10,A!20,B,210~L16~ph10/0 h20/0 qc210/20 x1 ;;XC1Q.-=,~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XCAS', '1') + Cell(61667, 'XCAS', '22') + Cell(61667, 'XCAS', '0') + Cell(61667, 'XCAS', '2') + Cell(61667, 'XCAS', '02') + Cell(61667, 'XCAS', '-') + Cell(61667, 'XCAB', '1') + Cell(61667, 'XCAB', '22') + Cell(61667, 'XCAB', '0') + Cell(61667, 'XCAB', '2'));
        Observer.Expect('cells', 'XCAS.1=10,A~L7~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A!20,B!120,n2!!220,n2~L27~ph10/0 h20/0 qc110/20 x0 x1 c120/20 c210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A,~L8~ph10/0 qP10A/0;;XCAS.2=10,A!120,n2~L14~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAS.02=10,A!20,B!220,n2~L19~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.-=,~L4~pqP0/0;;XCAB.1=10,A~L7~ph10/0 qc110/10 x0 P10A/110n1;;XCAB.22=10,A!20,B!120,n2!!220,n2~L27~ph10/0 h20/0 qc110/20 x0 c120/20 c210/20 x0 c220/20 P20B/220n2;;XCAB.0=10,A,~L8~ph10/0 qP10A/0;;XCAB.2=10,A!120,n2~L14~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9SNVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61667, 'XCAB', '02') + Cell(61667, 'XCAB', '-') + Cell(61667, 'XCAQ', '1') + Cell(61667, 'XCAQ', '22') + Cell(61667, 'XCAQ', '0') + Cell(61667, 'XCAQ', '2') + Cell(61667, 'XCAQ', '02') + Cell(61667, 'XCAQ', '-'));
        Observer.Expect('cells', 'XCAB.02=10,A!20,B!220,n2~L19~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.-=,~L4~pqP0/0;;XCAQ.1=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.22=10,A!20,B~L12~ph10/0 h20/0 qc110/20 x0 ;;XCAQ.0=10,A,~L8~ph10/0 qP10A/0;;XCAQ.2=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.02=10,A!20,B~L12~ph10/0 h20/0 qc210/20 x0 ;;XCAQ.-=,~L4~pqP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XH0S', '1') + Cell(61668, 'XH0S', '22') + Cell(61668, 'XH0S', '0') + Cell(61668, 'XH0S', '2') + Cell(61668, 'XH0S', '02') + Cell(61668, 'XH0S', '-') + Cell(61668, 'XH0B', '1') + Cell(61668, 'XH0B', '22') + Cell(61668, 'XH0B', '0') + Cell(61668, 'XH0B', '2'));
        Observer.Expect('cells', 'XH0S.1=A,110,n1~L11~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A,110,n1!120,n2!20,B,210,n1!220,n2~L37~ph10/0 x0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH0S.0=A,~L5~ph10/0 x0 qP10A/0;;XH0S.2=A,110,n1!120,n2~L18~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH0S.02=A,!20,B,210,n1!220,n2~L24~ph10/0 x0 qh20/0 qc210/20 c220/20 P20B/220n2;;XH0S.-=~L3~pP0/0;;XH0B.1=~L3~ph10/0 x0 P10A/0;;XH0B.22=!20,B,210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.2=~L3~ph10/0 x0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XH0B', '02') + Cell(61668, 'XH0B', '-') + Cell(61668, 'XH0Q', '1') + Cell(61668, 'XH0Q', '22') + Cell(61668, 'XH0Q', '0') + Cell(61668, 'XH0Q', '2') + Cell(61668, 'XH0Q', '02') + Cell(61668, 'XH0Q', '-') + Cell(61668, 'XH1S', '1') + Cell(61668, 'XH1S', '22'));
        Observer.Expect('cells', 'XH0B.02=!20,B,210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.-=~L3~pP0/0;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH0Q.02=~L3~ph10/0 x0 ;;XH0Q.-=~L3~pP0/0;;XH1S.1=10,110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10,110,n1!120,n2!20,B,210,n1!220,n2~L38~ph10/0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XH1S', '0') + Cell(61668, 'XH1S', '2') + Cell(61668, 'XH1S', '02') + Cell(61668, 'XH1S', '-') + Cell(61668, 'XH1B', '1') + Cell(61668, 'XH1B', '22') + Cell(61668, 'XH1B', '0') + Cell(61668, 'XH1B', '2') + Cell(61668, 'XH1B', '02') + Cell(61668, 'XH1B', '-'));
        Observer.Expect('cells', 'XH1S.0=10,~L6~ph10/0 x1 qP10A/0;;XH1S.2=10,110,n1!120,n2~L19~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH1S.02=10,!20,B,210,n1!220,n2~L25~ph10/0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XH1S.-=~L3~pP0/0;;XH1B.1=10~L5~ph10/0 x1 P10A/0;;XH1B.22=10!20,B,210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.2=10~L5~ph10/0 x1 P10A/0;;XH1B.02=10!20,B,210,n1!220,n2~L24~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XH1Q', '1') + Cell(61668, 'XH1Q', '22') + Cell(61668, 'XH1Q', '0') + Cell(61668, 'XH1Q', '2') + Cell(61668, 'XH1Q', '02') + Cell(61668, 'XH1Q', '-') + Cell(61668, 'XHAS', '1') + Cell(61668, 'XHAS', '22') + Cell(61668, 'XHAS', '0') + Cell(61668, 'XHAS', '2'));
        Observer.Expect('cells', 'XH1Q.1=10~L5~ph10/0 x1 ;;XH1Q.22=10~L5~ph10/0 x1 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.2=10~L5~ph10/0 x1 ;;XH1Q.02=10~L5~ph10/0 x1 ;;XH1Q.-=~L3~pP0/0;;XHAS.1=110,n1~L9~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=110,n1!120,n2!20,B,210,n1!220,n2~L35~ph10/0 x0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XHAS.0=~L3~ph10/0 x0 x1 qP10A/0;;XHAS.2=110,n1!120,n2~L16~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XHAS', '02') + Cell(61668, 'XHAS', '-') + Cell(61668, 'XHAB', '1') + Cell(61668, 'XHAB', '22') + Cell(61668, 'XHAB', '0') + Cell(61668, 'XHAB', '2') + Cell(61668, 'XHAB', '02') + Cell(61668, 'XHAB', '-') + Cell(61668, 'XHAQ', '1') + Cell(61668, 'XHAQ', '22'));
        Observer.Expect('cells', 'XHAS.02=!20,B,210,n1!220,n2~L22~ph10/0 x0 x1 qh20/0 qc210/20 c220/20 P20B/220n2;;XHAS.-=~L3~pP0/0;;XHAB.1=~L3~ph10/0 x0 P10A/0;;XHAB.22=!20,B,210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.0=~L3~ph10/0 x0 P10A/0;;XHAB.2=~L3~ph10/0 x0 P10A/0;;XHAB.02=!20,B,210,n1!220,n2~L22~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XHAB.-=~L3~pP0/0;;XHAQ.1=~L3~ph10/0 x0 ;;XHAQ.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XHAQ', '0') + Cell(61668, 'XHAQ', '2') + Cell(61668, 'XHAQ', '02') + Cell(61668, 'XHAQ', '-') + Cell(61668, 'XC0S', '1') + Cell(61668, 'XC0S', '22') + Cell(61668, 'XC0S', '0') + Cell(61668, 'XC0S', '2') + Cell(61668, 'XC0S', '02') + Cell(61668, 'XC0S', '-'));
        Observer.Expect('cells', 'XHAQ.0=~L3~ph10/0 x0 ;;XHAQ.2=~L3~ph10/0 x0 ;;XHAQ.02=~L3~ph10/0 x0 ;;XHAQ.-=~L3~pP0/0;;XC0S.1=10,A,n1~L10~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A,n1!120,n2!20,B,n1!220,n2~L32~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A,~L8~ph10/0 qP10A/0;;XC0S.2=10,A,n1!120,n2~L17~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0S.02=10,A,!20,B,n1!220,n2~L23~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XC0B', '1') + Cell(61668, 'XC0B', '22') + Cell(61668, 'XC0B', '0') + Cell(61668, 'XC0B', '2') + Cell(61668, 'XC0B', '02') + Cell(61668, 'XC0B', '-') + Cell(61668, 'XC0Q', '1') + Cell(61668, 'XC0Q', '22') + Cell(61668, 'XC0Q', '0') + Cell(61668, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.1=10,A~L7~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A!120,n2!20,B!220,n2~L26~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0B.0=10,A,~L8~ph10/0 qP10A/0;;XC0B.2=10,A!120,n2~L14~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC0B.02=10,A,!20,B!220,n2~L20~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0B.-=~L3~pP0/0;;XC0Q.1=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.22=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.0=10,A,~L8~ph10/0 qP10A/0;;XC0Q.2=10,A~L7~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data7_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XC0Q', '02') + Cell(61668, 'XC0Q', '-') + Cell(61668, 'XC1S', '1') + Cell(61668, 'XC1S', '22') + Cell(61668, 'XC1S', '0') + Cell(61668, 'XC1S', '2') + Cell(61668, 'XC1S', '02') + Cell(61668, 'XC1S', '-') + Cell(61668, 'XC1B', '1') + Cell(61668, 'XC1B', '22'));
        Observer.Expect('cells', 'XC0Q.02=10,A,!20,B~L13~ph10/0 qh20/0 qc210/20 x0 ;;XC0Q.-=~L3~pP0/0;;XC1S.1=10,A,110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A,110!120,n2!20,B,210!220,n2~L34~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A,~L8~ph10/0 qP10A/0;;XC1S.2=10,A,110!120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1S.02=10,A,!20,B,210!220,n2~L24~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.-=~L3~pP0/0;;XC1B.1=10,A,110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A,110!120,n2!20,B,210!220,n2~L34~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data8_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XC1B', '0') + Cell(61668, 'XC1B', '2') + Cell(61668, 'XC1B', '02') + Cell(61668, 'XC1B', '-') + Cell(61668, 'XC1Q', '1') + Cell(61668, 'XC1Q', '22') + Cell(61668, 'XC1Q', '0') + Cell(61668, 'XC1Q', '2') + Cell(61668, 'XC1Q', '02') + Cell(61668, 'XC1Q', '-'));
        Observer.Expect('cells', 'XC1B.0=10,A,~L8~ph10/0 qP10A/0;;XC1B.2=10,A,110!120,n2~L18~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC1B.02=10,A,!20,B,210!220,n2~L24~ph10/0 qh20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.-=~L3~pP0/0;;XC1Q.1=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.22=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.0=10,A,~L8~ph10/0 qP10A/0;;XC1Q.2=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.02=10,A,!20,B,210~L17~ph10/0 qh20/0 qc210/20 x1 ;;XC1Q.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data9_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XCAS', '1') + Cell(61668, 'XCAS', '22') + Cell(61668, 'XCAS', '0') + Cell(61668, 'XCAS', '2') + Cell(61668, 'XCAS', '02') + Cell(61668, 'XCAS', '-') + Cell(61668, 'XCAB', '1') + Cell(61668, 'XCAB', '22') + Cell(61668, 'XCAB', '0') + Cell(61668, 'XCAB', '2'));
        Observer.Expect('cells', 'XCAS.1=10,A~L7~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A!120,n2!20,B!220,n2~L26~ph10/0 qc110/10 x0 x1 c120/10 h20/120 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A,~L8~ph10/0 qP10A/0;;XCAS.2=10,A!120,n2~L14~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XCAS.02=10,A,!20,B!220,n2~L20~ph10/0 qh20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.-=~L3~pP0/0;;XCAB.1=10,A~L7~ph10/0 qc110/10 x0 P10A/110n1;;XCAB.22=10,A!120,n2!20,B!220,n2~L26~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XCAB.0=10,A,~L8~ph10/0 qP10A/0;;XCAB.2=10,A!120,n2~L14~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S9NLVF_UZUZ_Data10_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61668, 'XCAB', '02') + Cell(61668, 'XCAB', '-') + Cell(61668, 'XCAQ', '1') + Cell(61668, 'XCAQ', '22') + Cell(61668, 'XCAQ', '0') + Cell(61668, 'XCAQ', '2') + Cell(61668, 'XCAQ', '02') + Cell(61668, 'XCAQ', '-'));
        Observer.Expect('cells', 'XCAB.02=10,A,!20,B!220,n2~L20~ph10/0 qh20/0 qc210/20 x0 c220/20 P20B/220n2;;XCAB.-=~L3~pP0/0;;XCAQ.1=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.22=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.0=10,A,~L8~ph10/0 qP10A/0;;XCAQ.2=10,A~L7~ph10/0 qc110/10 x0 ;;XCAQ.02=10,A,!20,B~L13~ph10/0 qh20/0 qc210/20 x0 ;;XCAQ.-=~L3~pP0/0;;');
        Observer.Verify();
    end;

    local procedure Cell(Port: Integer; Mode: Text; Data: Text): Text
var
        S: Codeunit "XTSE State";
    begin
        exit(S.RunCell(Port, Mode, Data) + ';;');
    end;
}
