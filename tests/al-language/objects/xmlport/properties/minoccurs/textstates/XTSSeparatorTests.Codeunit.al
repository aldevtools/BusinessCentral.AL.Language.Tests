// CLAIM: separator tokens, a table view, a skipped last record and left out columns give the measured text.
// Each cell is "<port mode>.<data>=<exported text>~...": the helper "XTSS State" builds it.
codeunit 61907 "LT XTS Separator Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure S0SLVT_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61611, 'N', '-') + Cell(61611, 'N', '0') + Cell(61611, 'N', '1') + Cell(61611, 'N', '2') + Cell(61611, 'N', '10') + Cell(61611, 'N', '01') + Cell(61611, 'V1', '10') + Cell(61611, 'V1', '01') + Cell(61611, 'V1', '00') + Cell(61611, 'V2', '10'));
        Observer.Expect('cells', 'N.-=||~L7~pqP0/0;;N.0=10,A||~L11~ph10/0 qP10A/0;;N.1=10,A||110,n1~L17~ph10/0 qc110/10 P10A/110n1;;N.2=10,A||110,n1|120,n2~L25~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A||~L11~ph10/0 qP20B/0;;N.01=10,A||210,n1~L17~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A||110,n1~L17~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A||~L11~ph10/0 qP10A/0;;V1.00=10,A||~L11~ph10/0 qP10A/0;;V2.10=20,B||~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S0SLVT_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61611, 'V2', '01') + Cell(61611, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B||210,n1~L17~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B||~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S1SLVT_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61612, 'N', '-') + Cell(61612, 'N', '0') + Cell(61612, 'N', '1') + Cell(61612, 'N', '2') + Cell(61612, 'N', '10') + Cell(61612, 'N', '01') + Cell(61612, 'V1', '10') + Cell(61612, 'V1', '01') + Cell(61612, 'V1', '00') + Cell(61612, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pqP0/0;;N.0=10,A~L7~ph10/0 qP10A/0;;N.1=10,A|110,n1~L15~ph10/0 qc110/10 P10A/110n1;;N.2=10,A|110,n1|120,n2~L23~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A~L7~ph10/0 qP20B/0;;N.01=10,A|210,n1~L15~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A|110,n1~L15~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A~L7~ph10/0 qP10A/0;;V1.00=10,A~L7~ph10/0 qP10A/0;;V2.10=20,B~L7~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S1SLVT_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61612, 'V2', '01') + Cell(61612, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B|210,n1~L15~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B~L7~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61613, 'N', '-') + Cell(61613, 'N', '0') + Cell(61613, 'N', '1') + Cell(61613, 'N', '2') + Cell(61613, 'N', '10') + Cell(61613, 'N', '01') + Cell(61613, 'V1', '10') + Cell(61613, 'V1', '01') + Cell(61613, 'V1', '00') + Cell(61613, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@~L4~pqP0/0;;N.0=10,A@~L8~ph10/0 qP10A/0;;N.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;N.2=10,A@110,n1|120,n2~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A@~L8~ph10/0 qP20B/0;;N.01=10,A@210,n1~L14~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A@~L8~ph10/0 qP10A/0;;V1.00=10,A@~L8~ph10/0 qP10A/0;;V2.10=20,B@~L8~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61613, 'V2', '01') + Cell(61613, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B@210,n1~L14~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B@~L8~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S3SLVT_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61614, 'N', '-') + Cell(61614, 'N', '0') + Cell(61614, 'N', '1') + Cell(61614, 'N', '2') + Cell(61614, 'N', '10') + Cell(61614, 'N', '01') + Cell(61614, 'V1', '10') + Cell(61614, 'V1', '01') + Cell(61614, 'V1', '00') + Cell(61614, 'V2', '10'));
        Observer.Expect('cells', 'N.-=|~L5~pqP0/0;;N.0=10,A|~L9~ph10/0 qP10A/0;;N.1=10,A|110,n1~L15~ph10/0 qc110/10 P10A/110n1;;N.2=10,A|110,n1!120,n2~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A|~L9~ph10/0 qP20B/0;;N.01=10,A|210,n1~L15~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A|110,n1~L15~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A|~L9~ph10/0 qP10A/0;;V1.00=10,A|~L9~ph10/0 qP10A/0;;V2.10=20,B|~L9~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S3SLVT_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61614, 'V2', '01') + Cell(61614, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B|210,n1~L15~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B|~L9~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61615, 'N', '-') + Cell(61615, 'N', '0') + Cell(61615, 'N', '1') + Cell(61615, 'N', '2') + Cell(61615, 'N', '10') + Cell(61615, 'N', '01') + Cell(61615, 'V1', '10') + Cell(61615, 'V1', '01') + Cell(61615, 'V1', '00') + Cell(61615, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@~L4~pqP0/0;;N.0=10,A@~L8~ph10/0 qP10A/0;;N.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;N.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A@~L8~ph10/0 qP20B/0;;N.01=10,A@210,n1~L14~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A@~L8~ph10/0 qP10A/0;;V1.00=10,A@~L8~ph10/0 qP10A/0;;V2.10=20,B@~L8~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVT_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61615, 'V2', '01') + Cell(61615, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B@210,n1~L14~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B@~L8~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S5SLVT_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61616, 'N', '-') + Cell(61616, 'N', '0') + Cell(61616, 'N', '1') + Cell(61616, 'N', '2') + Cell(61616, 'N', '10') + Cell(61616, 'N', '01') + Cell(61616, 'V1', '10') + Cell(61616, 'V1', '01') + Cell(61616, 'V1', '00') + Cell(61616, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@|~L6~pqP0/0;;N.0=10,A@|~L10~ph10/0 qP10A/0;;N.1=10,A@|110,n1~L16~ph10/0 qc110/10 P10A/110n1;;N.2=10,A@|110,n1|120,n2~L24~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A@|~L10~ph10/0 qP20B/0;;N.01=10,A@|210,n1~L16~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A@|110,n1~L16~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A@|~L10~ph10/0 qP10A/0;;V1.00=10,A@|~L10~ph10/0 qP10A/0;;V2.10=20,B@|~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S5SLVT_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61616, 'V2', '01') + Cell(61616, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B@|210,n1~L16~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B@|~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S6SLVT_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61617, 'N', '-') + Cell(61617, 'N', '0') + Cell(61617, 'N', '1') + Cell(61617, 'N', '2') + Cell(61617, 'N', '10') + Cell(61617, 'N', '01') + Cell(61617, 'V1', '10') + Cell(61617, 'V1', '01') + Cell(61617, 'V1', '00') + Cell(61617, 'V2', '10'));
        Observer.Expect('cells', 'N.-=|@~L6~pqP0/0;;N.0=10,A|@~L10~ph10/0 qP10A/0;;N.1=10,A|@110,n1~L16~ph10/0 qc110/10 P10A/110n1;;N.2=10,A|@110,n1|120,n2~L24~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A|@~L10~ph10/0 qP20B/0;;N.01=10,A|@210,n1~L16~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A|@110,n1~L16~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A|@~L10~ph10/0 qP10A/0;;V1.00=10,A|@~L10~ph10/0 qP10A/0;;V2.10=20,B|@~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S6SLVT_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61617, 'V2', '01') + Cell(61617, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B|@210,n1~L16~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B|@~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S7SLVT_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61618, 'N', '-') + Cell(61618, 'N', '0') + Cell(61618, 'N', '1') + Cell(61618, 'N', '2') + Cell(61618, 'N', '10') + Cell(61618, 'N', '01') + Cell(61618, 'V1', '10') + Cell(61618, 'V1', '01') + Cell(61618, 'V1', '00') + Cell(61618, 'V2', '10'));
        Observer.Expect('cells', 'N.-=||~L7~pqP0/0;;N.0=10,A||~L11~ph10/0 qP10A/0;;N.1=10,A||110,n1~L17~ph10/0 qc110/10 P10A/110n1;;N.2=10,A||110,n1!120,n2~L24~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A||~L11~ph10/0 qP20B/0;;N.01=10,A||210,n1~L17~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A||110,n1~L17~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A||~L11~ph10/0 qP10A/0;;V1.00=10,A||~L11~ph10/0 qP10A/0;;V2.10=20,B||~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S7SLVT_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61618, 'V2', '01') + Cell(61618, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B||210,n1~L17~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B||~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S0SLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61619, 'N', '-') + Cell(61619, 'N', '0') + Cell(61619, 'N', '1') + Cell(61619, 'N', '2') + Cell(61619, 'N', '10') + Cell(61619, 'N', '01') + Cell(61619, 'V1', '10') + Cell(61619, 'V1', '01') + Cell(61619, 'V1', '00') + Cell(61619, 'V2', '10'));
        Observer.Expect('cells', 'N.-=||~L7~pqP0/0;;N.0=10,A||~L11~ph10/0 qP10A/0;;N.1=10,A||110,n1~L17~ph10/0 qc110/10 P10A/110n1;;N.2=10,A||110,n1|120,n2~L25~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A||~L11~ph10/0 qP20B/0;;N.01=10,A||210,n1~L17~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A||110,n1~L17~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A||~L11~ph10/0 qP10A/0;;V1.00=10,A||~L11~ph10/0 qP10A/0;;V2.10=20,B||~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S0SLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61619, 'V2', '01') + Cell(61619, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B||210,n1~L17~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B||~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S1SLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61620, 'N', '-') + Cell(61620, 'N', '0') + Cell(61620, 'N', '1') + Cell(61620, 'N', '2') + Cell(61620, 'N', '10') + Cell(61620, 'N', '01') + Cell(61620, 'V1', '10') + Cell(61620, 'V1', '01') + Cell(61620, 'V1', '00') + Cell(61620, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pqP0/0;;N.0=10,A~L7~ph10/0 qP10A/0;;N.1=10,A|110,n1~L15~ph10/0 qc110/10 P10A/110n1;;N.2=10,A|110,n1|120,n2~L23~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A~L7~ph10/0 qP20B/0;;N.01=10,A|210,n1~L15~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A|110,n1~L15~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A~L7~ph10/0 qP10A/0;;V1.00=10,A~L7~ph10/0 qP10A/0;;V2.10=20,B~L7~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S1SLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61620, 'V2', '01') + Cell(61620, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B|210,n1~L15~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B~L7~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61621, 'N', '-') + Cell(61621, 'N', '0') + Cell(61621, 'N', '1') + Cell(61621, 'N', '2') + Cell(61621, 'N', '10') + Cell(61621, 'N', '01') + Cell(61621, 'V1', '10') + Cell(61621, 'V1', '01') + Cell(61621, 'V1', '00') + Cell(61621, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@~L4~pqP0/0;;N.0=10,A@~L8~ph10/0 qP10A/0;;N.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;N.2=10,A@110,n1|120,n2~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A@~L8~ph10/0 qP20B/0;;N.01=10,A@210,n1~L14~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A@~L8~ph10/0 qP10A/0;;V1.00=10,A@~L8~ph10/0 qP10A/0;;V2.10=20,B@~L8~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61621, 'V2', '01') + Cell(61621, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B@210,n1~L14~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B@~L8~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S3SLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61622, 'N', '-') + Cell(61622, 'N', '0') + Cell(61622, 'N', '1') + Cell(61622, 'N', '2') + Cell(61622, 'N', '10') + Cell(61622, 'N', '01') + Cell(61622, 'V1', '10') + Cell(61622, 'V1', '01') + Cell(61622, 'V1', '00') + Cell(61622, 'V2', '10'));
        Observer.Expect('cells', 'N.-=|~L5~pqP0/0;;N.0=10,A|~L9~ph10/0 qP10A/0;;N.1=10,A|110,n1~L15~ph10/0 qc110/10 P10A/110n1;;N.2=10,A|110,n1!120,n2~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A|~L9~ph10/0 qP20B/0;;N.01=10,A|210,n1~L15~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A|110,n1~L15~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A|~L9~ph10/0 qP10A/0;;V1.00=10,A|~L9~ph10/0 qP10A/0;;V2.10=20,B|~L9~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S3SLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61622, 'V2', '01') + Cell(61622, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B|210,n1~L15~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B|~L9~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61623, 'N', '-') + Cell(61623, 'N', '0') + Cell(61623, 'N', '1') + Cell(61623, 'N', '2') + Cell(61623, 'N', '10') + Cell(61623, 'N', '01') + Cell(61623, 'V1', '10') + Cell(61623, 'V1', '01') + Cell(61623, 'V1', '00') + Cell(61623, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@~L4~pqP0/0;;N.0=10,A@~L8~ph10/0 qP10A/0;;N.1=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;N.2=10,A@110,n1!120,n2~L21~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A@~L8~ph10/0 qP20B/0;;N.01=10,A@210,n1~L14~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A@110,n1~L14~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A@~L8~ph10/0 qP10A/0;;V1.00=10,A@~L8~ph10/0 qP10A/0;;V2.10=20,B@~L8~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61623, 'V2', '01') + Cell(61623, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B@210,n1~L14~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B@~L8~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S5SLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61624, 'N', '-') + Cell(61624, 'N', '0') + Cell(61624, 'N', '1') + Cell(61624, 'N', '2') + Cell(61624, 'N', '10') + Cell(61624, 'N', '01') + Cell(61624, 'V1', '10') + Cell(61624, 'V1', '01') + Cell(61624, 'V1', '00') + Cell(61624, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@|~L6~pqP0/0;;N.0=10,A@|~L10~ph10/0 qP10A/0;;N.1=10,A@|110,n1~L16~ph10/0 qc110/10 P10A/110n1;;N.2=10,A@|110,n1|120,n2~L24~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A@|~L10~ph10/0 qP20B/0;;N.01=10,A@|210,n1~L16~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A@|110,n1~L16~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A@|~L10~ph10/0 qP10A/0;;V1.00=10,A@|~L10~ph10/0 qP10A/0;;V2.10=20,B@|~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S5SLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61624, 'V2', '01') + Cell(61624, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B@|210,n1~L16~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B@|~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S6SLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61625, 'N', '-') + Cell(61625, 'N', '0') + Cell(61625, 'N', '1') + Cell(61625, 'N', '2') + Cell(61625, 'N', '10') + Cell(61625, 'N', '01') + Cell(61625, 'V1', '10') + Cell(61625, 'V1', '01') + Cell(61625, 'V1', '00') + Cell(61625, 'V2', '10'));
        Observer.Expect('cells', 'N.-=|@~L6~pqP0/0;;N.0=10,A|@~L10~ph10/0 qP10A/0;;N.1=10,A|@110,n1~L16~ph10/0 qc110/10 P10A/110n1;;N.2=10,A|@110,n1|120,n2~L24~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A|@~L10~ph10/0 qP20B/0;;N.01=10,A|@210,n1~L16~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A|@110,n1~L16~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A|@~L10~ph10/0 qP10A/0;;V1.00=10,A|@~L10~ph10/0 qP10A/0;;V2.10=20,B|@~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S6SLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61625, 'V2', '01') + Cell(61625, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B|@210,n1~L16~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B|@~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S7SLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61626, 'N', '-') + Cell(61626, 'N', '0') + Cell(61626, 'N', '1') + Cell(61626, 'N', '2') + Cell(61626, 'N', '10') + Cell(61626, 'N', '01') + Cell(61626, 'V1', '10') + Cell(61626, 'V1', '01') + Cell(61626, 'V1', '00') + Cell(61626, 'V2', '10'));
        Observer.Expect('cells', 'N.-=||~L7~pqP0/0;;N.0=10,A||~L11~ph10/0 qP10A/0;;N.1=10,A||110,n1~L17~ph10/0 qc110/10 P10A/110n1;;N.2=10,A||110,n1!120,n2~L24~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A||~L11~ph10/0 qP20B/0;;N.01=10,A||210,n1~L17~ph10/0 qc210/20 P20B/210n1;;V1.10=10,A||110,n1~L17~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A||~L11~ph10/0 qP10A/0;;V1.00=10,A||~L11~ph10/0 qP10A/0;;V2.10=20,B||~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S7SLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61626, 'V2', '01') + Cell(61626, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B||210,n1~L17~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B||~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S0SLFF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61627, 'N', '-') + Cell(61627, 'N', '0') + Cell(61627, 'N', '1') + Cell(61627, 'N', '2') + Cell(61627, 'N', '10') + Cell(61627, 'N', '01') + Cell(61627, 'V1', '10') + Cell(61627, 'V1', '01') + Cell(61627, 'V1', '00') + Cell(61627, 'V2', '10'));
        Observer.Expect('cells', 'N.-=||~L7~pqP0/0;;N.0=10   A   ||~L16~ph10/0 qP10A/0;;N.1=10   A   ||110  n1  ~L25~ph10/0 qc110/10 P10A/110n1;;N.2=10   A   ||110  n1  |120  n2  ~L36~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10   A   ||~L16~ph10/0 qP20B/0;;N.01=10   A   ||210  n1  ~L25~ph10/0 qc210/20 P20B/210n1;;V1.10=10   A   ||110  n1  ~L25~ph10/0 qc110/10 P10A/110n1;;V1.01=10   A   ||~L16~ph10/0 qP10A/0;;V1.00=10   A   ||~L16~ph10/0 qP10A/0;;V2.10=20   B   ||~L16~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S0SLFF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61627, 'V2', '01') + Cell(61627, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20   B   ||210  n1  ~L25~ph20/0 qc210/20 P20B/210n1;;V2.00=20   B   ||~L16~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S1SLFF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61628, 'N', '-') + Cell(61628, 'N', '0') + Cell(61628, 'N', '1') + Cell(61628, 'N', '2') + Cell(61628, 'N', '10') + Cell(61628, 'N', '01') + Cell(61628, 'V1', '10') + Cell(61628, 'V1', '01') + Cell(61628, 'V1', '00') + Cell(61628, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pqP0/0;;N.0=10   A   ~L12~ph10/0 qP10A/0;;N.1=10   A   |110  n1  ~L23~ph10/0 qc110/10 P10A/110n1;;N.2=10   A   |110  n1  |120  n2  ~L34~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10   A   ~L12~ph10/0 qP20B/0;;N.01=10   A   |210  n1  ~L23~ph10/0 qc210/20 P20B/210n1;;V1.10=10   A   |110  n1  ~L23~ph10/0 qc110/10 P10A/110n1;;V1.01=10   A   ~L12~ph10/0 qP10A/0;;V1.00=10   A   ~L12~ph10/0 qP10A/0;;V2.10=20   B   ~L12~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S1SLFF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61628, 'V2', '01') + Cell(61628, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20   B   |210  n1  ~L23~ph20/0 qc210/20 P20B/210n1;;V2.00=20   B   ~L12~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61629, 'N', '-') + Cell(61629, 'N', '0') + Cell(61629, 'N', '1') + Cell(61629, 'N', '2') + Cell(61629, 'N', '10') + Cell(61629, 'N', '01') + Cell(61629, 'V1', '10') + Cell(61629, 'V1', '01') + Cell(61629, 'V1', '00') + Cell(61629, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@~L4~pqP0/0;;N.0=10   A   @~L13~ph10/0 qP10A/0;;N.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;N.2=10   A   @110  n1  |120  n2  ~L33~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10   A   @~L13~ph10/0 qP20B/0;;N.01=10   A   @210  n1  ~L22~ph10/0 qc210/20 P20B/210n1;;V1.10=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;V1.01=10   A   @~L13~ph10/0 qP10A/0;;V1.00=10   A   @~L13~ph10/0 qP10A/0;;V2.10=20   B   @~L13~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61629, 'V2', '01') + Cell(61629, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20   B   @210  n1  ~L22~ph20/0 qc210/20 P20B/210n1;;V2.00=20   B   @~L13~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S3SLFF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61630, 'N', '-') + Cell(61630, 'N', '0') + Cell(61630, 'N', '1') + Cell(61630, 'N', '2') + Cell(61630, 'N', '10') + Cell(61630, 'N', '01') + Cell(61630, 'V1', '10') + Cell(61630, 'V1', '01') + Cell(61630, 'V1', '00') + Cell(61630, 'V2', '10'));
        Observer.Expect('cells', 'N.-=|~L5~pqP0/0;;N.0=10   A   |~L14~ph10/0 qP10A/0;;N.1=10   A   |110  n1  ~L23~ph10/0 qc110/10 P10A/110n1;;N.2=10   A   |110  n1  !120  n2  ~L33~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10   A   |~L14~ph10/0 qP20B/0;;N.01=10   A   |210  n1  ~L23~ph10/0 qc210/20 P20B/210n1;;V1.10=10   A   |110  n1  ~L23~ph10/0 qc110/10 P10A/110n1;;V1.01=10   A   |~L14~ph10/0 qP10A/0;;V1.00=10   A   |~L14~ph10/0 qP10A/0;;V2.10=20   B   |~L14~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S3SLFF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61630, 'V2', '01') + Cell(61630, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20   B   |210  n1  ~L23~ph20/0 qc210/20 P20B/210n1;;V2.00=20   B   |~L14~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61631, 'N', '-') + Cell(61631, 'N', '0') + Cell(61631, 'N', '1') + Cell(61631, 'N', '2') + Cell(61631, 'N', '10') + Cell(61631, 'N', '01') + Cell(61631, 'V1', '10') + Cell(61631, 'V1', '01') + Cell(61631, 'V1', '00') + Cell(61631, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@~L4~pqP0/0;;N.0=10   A   @~L13~ph10/0 qP10A/0;;N.1=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;N.2=10   A   @110  n1  !120  n2  ~L32~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10   A   @~L13~ph10/0 qP20B/0;;N.01=10   A   @210  n1  ~L22~ph10/0 qc210/20 P20B/210n1;;V1.10=10   A   @110  n1  ~L22~ph10/0 qc110/10 P10A/110n1;;V1.01=10   A   @~L13~ph10/0 qP10A/0;;V1.00=10   A   @~L13~ph10/0 qP10A/0;;V2.10=20   B   @~L13~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4SLFF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61631, 'V2', '01') + Cell(61631, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20   B   @210  n1  ~L22~ph20/0 qc210/20 P20B/210n1;;V2.00=20   B   @~L13~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S5SLFF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61632, 'N', '-') + Cell(61632, 'N', '0') + Cell(61632, 'N', '1') + Cell(61632, 'N', '2') + Cell(61632, 'N', '10') + Cell(61632, 'N', '01') + Cell(61632, 'V1', '10') + Cell(61632, 'V1', '01') + Cell(61632, 'V1', '00') + Cell(61632, 'V2', '10'));
        Observer.Expect('cells', 'N.-=@|~L6~pqP0/0;;N.0=10   A   @|~L15~ph10/0 qP10A/0;;N.1=10   A   @|110  n1  ~L24~ph10/0 qc110/10 P10A/110n1;;N.2=10   A   @|110  n1  |120  n2  ~L35~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10   A   @|~L15~ph10/0 qP20B/0;;N.01=10   A   @|210  n1  ~L24~ph10/0 qc210/20 P20B/210n1;;V1.10=10   A   @|110  n1  ~L24~ph10/0 qc110/10 P10A/110n1;;V1.01=10   A   @|~L15~ph10/0 qP10A/0;;V1.00=10   A   @|~L15~ph10/0 qP10A/0;;V2.10=20   B   @|~L15~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S5SLFF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61632, 'V2', '01') + Cell(61632, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20   B   @|210  n1  ~L24~ph20/0 qc210/20 P20B/210n1;;V2.00=20   B   @|~L15~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S6SLFF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61633, 'N', '-') + Cell(61633, 'N', '0') + Cell(61633, 'N', '1') + Cell(61633, 'N', '2') + Cell(61633, 'N', '10') + Cell(61633, 'N', '01') + Cell(61633, 'V1', '10') + Cell(61633, 'V1', '01') + Cell(61633, 'V1', '00') + Cell(61633, 'V2', '10'));
        Observer.Expect('cells', 'N.-=|@~L6~pqP0/0;;N.0=10   A   |@~L15~ph10/0 qP10A/0;;N.1=10   A   |@110  n1  ~L24~ph10/0 qc110/10 P10A/110n1;;N.2=10   A   |@110  n1  |120  n2  ~L35~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10   A   |@~L15~ph10/0 qP20B/0;;N.01=10   A   |@210  n1  ~L24~ph10/0 qc210/20 P20B/210n1;;V1.10=10   A   |@110  n1  ~L24~ph10/0 qc110/10 P10A/110n1;;V1.01=10   A   |@~L15~ph10/0 qP10A/0;;V1.00=10   A   |@~L15~ph10/0 qP10A/0;;V2.10=20   B   |@~L15~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S6SLFF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61633, 'V2', '01') + Cell(61633, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20   B   |@210  n1  ~L24~ph20/0 qc210/20 P20B/210n1;;V2.00=20   B   |@~L15~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S7SLFF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61634, 'N', '-') + Cell(61634, 'N', '0') + Cell(61634, 'N', '1') + Cell(61634, 'N', '2') + Cell(61634, 'N', '10') + Cell(61634, 'N', '01') + Cell(61634, 'V1', '10') + Cell(61634, 'V1', '01') + Cell(61634, 'V1', '00') + Cell(61634, 'V2', '10'));
        Observer.Expect('cells', 'N.-=||~L7~pqP0/0;;N.0=10   A   ||~L16~ph10/0 qP10A/0;;N.1=10   A   ||110  n1  ~L25~ph10/0 qc110/10 P10A/110n1;;N.2=10   A   ||110  n1  !120  n2  ~L35~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10   A   ||~L16~ph10/0 qP20B/0;;N.01=10   A   ||210  n1  ~L25~ph10/0 qc210/20 P20B/210n1;;V1.10=10   A   ||110  n1  ~L25~ph10/0 qc110/10 P10A/110n1;;V1.01=10   A   ||~L16~ph10/0 qP10A/0;;V1.00=10   A   ||~L16~ph10/0 qP10A/0;;V2.10=20   B   ||~L16~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S7SLFF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61634, 'V2', '01') + Cell(61634, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20   B   ||210  n1  ~L25~ph20/0 qc210/20 P20B/210n1;;V2.00=20   B   ||~L16~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S0NLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61635, 'N', '-') + Cell(61635, 'N', '0') + Cell(61635, 'N', '1') + Cell(61635, 'N', '2') + Cell(61635, 'N', '10') + Cell(61635, 'N', '01') + Cell(61635, 'V1', '10') + Cell(61635, 'V1', '01') + Cell(61635, 'V1', '00') + Cell(61635, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pP0/0;;N.0=10,A,||~L12~ph10/0 qP10A/0;;N.1=10,A,110,n1||~L18~ph10/0 qc110/10 P10A/110n1;;N.2=10,A,110,n1|120,n2||~L26~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A,110,n1||~L18~ph10/0 qc110/10 P20B/110n1;;N.01=10,A,||~L12~ph10/0 qP20B/0;;V1.10=10,A,110,n1||~L18~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A,||~L12~ph10/0 qP10A/0;;V1.00=10,A,||~L12~ph10/0 qP10A/0;;V2.10=20,B,||~L12~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S0NLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61635, 'V2', '01') + Cell(61635, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B,210,n1||~L18~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B,||~L12~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S1NLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61636, 'N', '-') + Cell(61636, 'N', '0') + Cell(61636, 'N', '1') + Cell(61636, 'N', '2') + Cell(61636, 'N', '10') + Cell(61636, 'N', '01') + Cell(61636, 'V1', '10') + Cell(61636, 'V1', '01') + Cell(61636, 'V1', '00') + Cell(61636, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pP0/0;;N.0=10,A,|~L10~ph10/0 qP10A/0;;N.1=10,A,110,n1|~L16~ph10/0 qc110/10 P10A/110n1;;N.2=10,A,110,n1|120,n2|~L24~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A,110,n1|~L16~ph10/0 qc110/10 P20B/110n1;;N.01=10,A,|~L10~ph10/0 qP20B/0;;V1.10=10,A,110,n1|~L16~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A,|~L10~ph10/0 qP10A/0;;V1.00=10,A,|~L10~ph10/0 qP10A/0;;V2.10=20,B,|~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S1NLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61636, 'V2', '01') + Cell(61636, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B,210,n1|~L16~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B,|~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61637, 'N', '-') + Cell(61637, 'N', '0') + Cell(61637, 'N', '1') + Cell(61637, 'N', '2') + Cell(61637, 'N', '10') + Cell(61637, 'N', '01') + Cell(61637, 'V1', '10') + Cell(61637, 'V1', '01') + Cell(61637, 'V1', '00') + Cell(61637, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pP0/0;;N.0=10,A,@~L9~ph10/0 qP10A/0;;N.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;N.2=10,A,110,n1|120,n2@~L23~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A,110,n1@~L15~ph10/0 qc110/10 P20B/110n1;;N.01=10,A,@~L9~ph10/0 qP20B/0;;V1.10=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A,@~L9~ph10/0 qP10A/0;;V1.00=10,A,@~L9~ph10/0 qP10A/0;;V2.10=20,B,@~L9~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61637, 'V2', '01') + Cell(61637, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B,210,n1@~L15~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B,@~L9~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S3NLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61638, 'N', '-') + Cell(61638, 'N', '0') + Cell(61638, 'N', '1') + Cell(61638, 'N', '2') + Cell(61638, 'N', '10') + Cell(61638, 'N', '01') + Cell(61638, 'V1', '10') + Cell(61638, 'V1', '01') + Cell(61638, 'V1', '00') + Cell(61638, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pP0/0;;N.0=10,A,|~L10~ph10/0 qP10A/0;;N.1=10,A,110,n1|~L16~ph10/0 qc110/10 P10A/110n1;;N.2=10,A,110,n1!120,n2|~L23~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A,110,n1|~L16~ph10/0 qc110/10 P20B/110n1;;N.01=10,A,|~L10~ph10/0 qP20B/0;;V1.10=10,A,110,n1|~L16~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A,|~L10~ph10/0 qP10A/0;;V1.00=10,A,|~L10~ph10/0 qP10A/0;;V2.10=20,B,|~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S3NLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61638, 'V2', '01') + Cell(61638, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B,210,n1|~L16~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B,|~L10~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61639, 'N', '-') + Cell(61639, 'N', '0') + Cell(61639, 'N', '1') + Cell(61639, 'N', '2') + Cell(61639, 'N', '10') + Cell(61639, 'N', '01') + Cell(61639, 'V1', '10') + Cell(61639, 'V1', '01') + Cell(61639, 'V1', '00') + Cell(61639, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pP0/0;;N.0=10,A,@~L9~ph10/0 qP10A/0;;N.1=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;N.2=10,A,110,n1!120,n2@~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A,110,n1@~L15~ph10/0 qc110/10 P20B/110n1;;N.01=10,A,@~L9~ph10/0 qP20B/0;;V1.10=10,A,110,n1@~L15~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A,@~L9~ph10/0 qP10A/0;;V1.00=10,A,@~L9~ph10/0 qP10A/0;;V2.10=20,B,@~L9~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S4NLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61639, 'V2', '01') + Cell(61639, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B,210,n1@~L15~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B,@~L9~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S5NLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61640, 'N', '-') + Cell(61640, 'N', '0') + Cell(61640, 'N', '1') + Cell(61640, 'N', '2') + Cell(61640, 'N', '10') + Cell(61640, 'N', '01') + Cell(61640, 'V1', '10') + Cell(61640, 'V1', '01') + Cell(61640, 'V1', '00') + Cell(61640, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pP0/0;;N.0=10,A,@|~L11~ph10/0 qP10A/0;;N.1=10,A,110,n1@|~L17~ph10/0 qc110/10 P10A/110n1;;N.2=10,A,110,n1|120,n2@|~L25~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A,110,n1@|~L17~ph10/0 qc110/10 P20B/110n1;;N.01=10,A,@|~L11~ph10/0 qP20B/0;;V1.10=10,A,110,n1@|~L17~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A,@|~L11~ph10/0 qP10A/0;;V1.00=10,A,@|~L11~ph10/0 qP10A/0;;V2.10=20,B,@|~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S5NLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61640, 'V2', '01') + Cell(61640, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B,210,n1@|~L17~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B,@|~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S6NLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61641, 'N', '-') + Cell(61641, 'N', '0') + Cell(61641, 'N', '1') + Cell(61641, 'N', '2') + Cell(61641, 'N', '10') + Cell(61641, 'N', '01') + Cell(61641, 'V1', '10') + Cell(61641, 'V1', '01') + Cell(61641, 'V1', '00') + Cell(61641, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pP0/0;;N.0=10,A,|@~L11~ph10/0 qP10A/0;;N.1=10,A,110,n1|@~L17~ph10/0 qc110/10 P10A/110n1;;N.2=10,A,110,n1|120,n2|@~L25~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A,110,n1|@~L17~ph10/0 qc110/10 P20B/110n1;;N.01=10,A,|@~L11~ph10/0 qP20B/0;;V1.10=10,A,110,n1|@~L17~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A,|@~L11~ph10/0 qP10A/0;;V1.00=10,A,|@~L11~ph10/0 qP10A/0;;V2.10=20,B,|@~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S6NLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61641, 'V2', '01') + Cell(61641, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B,210,n1|@~L17~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B,|@~L11~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S7NLVF_O1U1_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61642, 'N', '-') + Cell(61642, 'N', '0') + Cell(61642, 'N', '1') + Cell(61642, 'N', '2') + Cell(61642, 'N', '10') + Cell(61642, 'N', '01') + Cell(61642, 'V1', '10') + Cell(61642, 'V1', '01') + Cell(61642, 'V1', '00') + Cell(61642, 'V2', '10'));
        Observer.Expect('cells', 'N.-=~L3~pP0/0;;N.0=10,A,||~L12~ph10/0 qP10A/0;;N.1=10,A,110,n1||~L18~ph10/0 qc110/10 P10A/110n1;;N.2=10,A,110,n1!120,n2||~L25~ph10/0 qc110/10 c120/10 P10A/120n2;;N.10=10,A,110,n1||~L18~ph10/0 qc110/10 P20B/110n1;;N.01=10,A,||~L12~ph10/0 qP20B/0;;V1.10=10,A,110,n1||~L18~ph10/0 qc110/10 P10A/110n1;;V1.01=10,A,||~L12~ph10/0 qP10A/0;;V1.00=10,A,||~L12~ph10/0 qP10A/0;;V2.10=20,B,||~L12~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S7NLVF_O1U1_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61642, 'V2', '01') + Cell(61642, 'V2', '00'));
        Observer.Expect('cells', 'V2.01=20,B,210,n1||~L18~ph20/0 qc210/20 P20B/210n1;;V2.00=20,B,||~L12~ph20/0 qP20B/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2ONEVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61643, 'HSL', '0') + Cell(61643, 'HSL', '00') + Cell(61643, 'HSL', '000') + Cell(61643, 'XH0S', '0') + Cell(61643, 'XH0S', '00') + Cell(61643, 'XH1S', '0') + Cell(61643, 'XH1S', '00') + Cell(61643, 'XHAS', '0') + Cell(61643, 'XHAS', '00') + Cell(61643, 'XH0B', '0'));
        Observer.Expect('cells', 'HSL.0=~L3~ph10/0 P10A/0;;HSL.00=10,A~L7~ph10/0 h20/0 P20B/0;;HSL.000=10,A|20,B~L13~ph10/0 h20/0 h30/0 P30C/0;;XH0S.0=A~L4~ph10/0 x0 P10A/0;;XH0S.00=A|20,B~L10~ph10/0 x0 h20/0 P20B/0;;XH1S.0=10~L5~ph10/0 x1 P10A/0;;XH1S.00=10|20,B~L11~ph10/0 x1 h20/0 P20B/0;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=|20,B~L9~ph10/0 x0 x1 h20/0 P20B/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2ONEVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61643, 'XH0B', '00') + Cell(61643, 'XH1B', '0') + Cell(61643, 'XH1B', '00') + Cell(61643, 'XH0Q', '0') + Cell(61643, 'XH0Q', '00') + Cell(61643, 'XH1Q', '0') + Cell(61643, 'XH1Q', '00'));
        Observer.Expect('cells', 'XH0B.00=|20,B~L9~ph10/0 x0 h20/0 P20B/0;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.00=10|20,B~L11~ph10/0 x1 h20/0 P20B/0;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.00=~L3~ph10/0 x0 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.00=10~L5~ph10/0 x1 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2ONEVT_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61644, 'HSL', '0') + Cell(61644, 'HSL', '00') + Cell(61644, 'HSL', '000') + Cell(61644, 'XH0S', '0') + Cell(61644, 'XH0S', '00') + Cell(61644, 'XH1S', '0') + Cell(61644, 'XH1S', '00') + Cell(61644, 'XHAS', '0') + Cell(61644, 'XHAS', '00') + Cell(61644, 'XH0B', '0'));
        Observer.Expect('cells', 'HSL.0=~L3~ph10/0 P10A/0;;HSL.00=10,A~L7~ph10/0 h20/0 P20B/0;;HSL.000=10,A|20,B~L13~ph10/0 h20/0 h30/0 P30C/0;;XH0S.0=A~L4~ph10/0 x0 P10A/0;;XH0S.00=A|20,B~L10~ph10/0 x0 h20/0 P20B/0;;XH1S.0=10~L5~ph10/0 x1 P10A/0;;XH1S.00=10|20,B~L11~ph10/0 x1 h20/0 P20B/0;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=|20,B~L9~ph10/0 x0 x1 h20/0 P20B/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2ONEVT_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61644, 'XH0B', '00') + Cell(61644, 'XH1B', '0') + Cell(61644, 'XH1B', '00') + Cell(61644, 'XH0Q', '0') + Cell(61644, 'XH0Q', '00') + Cell(61644, 'XH1Q', '0') + Cell(61644, 'XH1Q', '00'));
        Observer.Expect('cells', 'XH0B.00=|20,B~L9~ph10/0 x0 h20/0 P20B/0;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.00=10|20,B~L11~ph10/0 x1 h20/0 P20B/0;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.00=~L3~ph10/0 x0 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.00=10~L5~ph10/0 x1 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2ONEFF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61645, 'HSL', '0') + Cell(61645, 'HSL', '00') + Cell(61645, 'HSL', '000') + Cell(61645, 'XH0S', '0') + Cell(61645, 'XH0S', '00') + Cell(61645, 'XH1S', '0') + Cell(61645, 'XH1S', '00') + Cell(61645, 'XHAS', '0') + Cell(61645, 'XHAS', '00') + Cell(61645, 'XH0B', '0'));
        Observer.Expect('cells', 'HSL.0=~L3~ph10/0 P10A/0;;HSL.00=10   A   ~L12~ph10/0 h20/0 P20B/0;;HSL.000=10   A   |20   B   ~L23~ph10/0 h20/0 h30/0 P30C/0;;XH0S.0=A   ~L7~ph10/0 x0 P10A/0;;XH0S.00=A   |20   B   ~L18~ph10/0 x0 h20/0 P20B/0;;XH1S.0=10   ~L8~ph10/0 x1 P10A/0;;XH1S.00=10   |20   B   ~L19~ph10/0 x1 h20/0 P20B/0;;XHAS.0=~L3~ph10/0 x0 x1 P10A/0;;XHAS.00=|20   B   ~L14~ph10/0 x0 x1 h20/0 P20B/0;;XH0B.0=~L3~ph10/0 x0 P10A/0;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2ONEFF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61645, 'XH0B', '00') + Cell(61645, 'XH1B', '0') + Cell(61645, 'XH1B', '00') + Cell(61645, 'XH0Q', '0') + Cell(61645, 'XH0Q', '00') + Cell(61645, 'XH1Q', '0') + Cell(61645, 'XH1Q', '00'));
        Observer.Expect('cells', 'XH0B.00=|20   B   ~L14~ph10/0 x0 h20/0 P20B/0;;XH1B.0=10   ~L8~ph10/0 x1 P10A/0;;XH1B.00=10   |20   B   ~L19~ph10/0 x1 h20/0 P20B/0;;XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.00=~L3~ph10/0 x0 ;;XH1Q.0=10   ~L8~ph10/0 x1 ;;XH1Q.00=10   ~L8~ph10/0 x1 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61646, 'HSL', '1') + Cell(61646, 'HSL', '2') + Cell(61646, 'HSL', '22') + Cell(61646, 'HSL', '302') + Cell(61646, 'CSL', '1') + Cell(61646, 'CSL', '2') + Cell(61646, 'CSL', '22') + Cell(61646, 'CSL', '302') + Cell(61646, 'XH0S', '1') + Cell(61646, 'XH0S', '22'));
        Observer.Expect('cells', 'HSL.1=@110,n1~L10~ph10/0 qc110/10 P10A/110n1;;HSL.2=@110,n1|120,n2~L18~ph10/0 qc110/10 c120/10 P10A/120n2;;HSL.22=10,A@210,n1|220,n2~L22~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HSL.302=10,A|20,B@310,n1|320,n2~L28~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CSL.1=10,A@~L8~ph10/0 qc110/10 P10A/110n1;;CSL.2=10,A@110,n1~L14~ph10/0 qc110/10 c120/10 P10A/120n2;;CSL.22=10,A|20,B@210,n1~L20~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CSL.302=10,A|20,B|30,C@310,n1~L26~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;XH0S.1=A@110,n1~L11~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A|20,B@210,n1|220,n2~L25~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61646, 'XH0S', '0') + Cell(61646, 'XH0S', '2') + Cell(61646, 'XH1S', '1') + Cell(61646, 'XH1S', '22') + Cell(61646, 'XH1S', '0') + Cell(61646, 'XH1S', '2') + Cell(61646, 'XHAS', '1') + Cell(61646, 'XHAS', '22') + Cell(61646, 'XHAS', '0') + Cell(61646, 'XHAS', '2'));
        Observer.Expect('cells', 'XH0S.0=A@~L5~ph10/0 x0 qP10A/0;;XH0S.2=A@110,n1|120,n2~L19~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH1S.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10|20,B@210,n1|220,n2~L26~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1S.0=10@~L6~ph10/0 x1 qP10A/0;;XH1S.2=10@110,n1|120,n2~L20~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XHAS.1=@110,n1~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=|20,B@210,n1|220,n2~L24~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=@110,n1|120,n2~L18~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61646, 'XH0B', '1') + Cell(61646, 'XH0B', '22') + Cell(61646, 'XH0B', '0') + Cell(61646, 'XH0B', '2') + Cell(61646, 'XH1B', '1') + Cell(61646, 'XH1B', '22') + Cell(61646, 'XH1B', '0') + Cell(61646, 'XH1B', '2') + Cell(61646, 'XH0Q', '1') + Cell(61646, 'XH0Q', '22'));
        Observer.Expect('cells', 'XH0B.1=@110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XH0B.22=|20,B@210,n1|220,n2~L24~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=@~L4~ph10/0 x0 qP10A/0;;XH0B.2=@110,n1|120,n2~L18~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH1B.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1B.22=10|20,B@210,n1|220,n2~L26~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10@~L6~ph10/0 x1 qP10A/0;;XH1B.2=10@110,n1|120,n2~L20~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61646, 'XH0Q', '0') + Cell(61646, 'XH0Q', '2') + Cell(61646, 'XH1Q', '1') + Cell(61646, 'XH1Q', '22') + Cell(61646, 'XH1Q', '0') + Cell(61646, 'XH1Q', '2') + Cell(61646, 'XC0S', '1') + Cell(61646, 'XC0S', '22') + Cell(61646, 'XC0S', '0') + Cell(61646, 'XC0S', '2'));
        Observer.Expect('cells', 'XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH1Q.1=10~L5~ph10/0 x1 ;;XH1Q.22=10~L5~ph10/0 x1 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.2=10~L5~ph10/0 x1 ;;XC0S.1=10,A@n1~L10~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A|20,B@n1|220,n2~L24~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A@~L8~ph10/0 qP10A/0;;XC0S.2=10,A@n1|120,n2~L18~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61646, 'XC1S', '1') + Cell(61646, 'XC1S', '22') + Cell(61646, 'XC1S', '0') + Cell(61646, 'XC1S', '2') + Cell(61646, 'XCAS', '1') + Cell(61646, 'XCAS', '22') + Cell(61646, 'XCAS', '0') + Cell(61646, 'XCAS', '2') + Cell(61646, 'XC0B', '1') + Cell(61646, 'XC0B', '22'));
        Observer.Expect('cells', 'XC1S.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A|20,B@210|220,n2~L25~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A@~L8~ph10/0 qP10A/0;;XC1S.2=10,A@110|120,n2~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A|20,B@|220,n2~L22~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A@~L8~ph10/0 qP10A/0;;XCAS.2=10,A@|120,n2~L16~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A|20,B@|220,n2~L22~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61646, 'XC0B', '0') + Cell(61646, 'XC0B', '2') + Cell(61646, 'XC1B', '1') + Cell(61646, 'XC1B', '22') + Cell(61646, 'XC1B', '0') + Cell(61646, 'XC1B', '2') + Cell(61646, 'XC0Q', '1') + Cell(61646, 'XC0Q', '22') + Cell(61646, 'XC0Q', '0') + Cell(61646, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.0=10,A@~L8~ph10/0 qP10A/0;;XC0B.2=10,A@|120,n2~L16~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC1B.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A|20,B@210|220,n2~L25~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.0=10,A@~L8~ph10/0 qP10A/0;;XC1B.2=10,A@110|120,n2~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC0Q.1=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.22=10,A|20,B~L13~ph10/0 h20/0 qc210/20 x0 ;;XC0Q.0=10,A@~L8~ph10/0 qP10A/0;;XC0Q.2=10,A~L7~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61646, 'XC1Q', '1') + Cell(61646, 'XC1Q', '22') + Cell(61646, 'XC1Q', '0') + Cell(61646, 'XC1Q', '2'));
        Observer.Expect('cells', 'XC1Q.1=10,A@110~L11~ph10/0 qc110/10 x1 ;;XC1Q.22=10,A|20,B@210~L17~ph10/0 h20/0 qc210/20 x1 ;;XC1Q.0=10,A@~L8~ph10/0 qP10A/0;;XC1Q.2=10,A@110~L11~ph10/0 qc110/10 x1 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61647, 'HSL', '1') + Cell(61647, 'HSL', '2') + Cell(61647, 'HSL', '22') + Cell(61647, 'HSL', '302') + Cell(61647, 'CSL', '1') + Cell(61647, 'CSL', '2') + Cell(61647, 'CSL', '22') + Cell(61647, 'CSL', '302') + Cell(61647, 'XH0S', '1') + Cell(61647, 'XH0S', '22'));
        Observer.Expect('cells', 'HSL.1=@110,n1~L10~ph10/0 qc110/10 P10A/110n1;;HSL.2=@110,n1|120,n2~L18~ph10/0 qc110/10 c120/10 P10A/120n2;;HSL.22=10,A@210,n1|220,n2~L22~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HSL.302=10,A|20,B@310,n1|320,n2~L28~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CSL.1=10,A@~L8~ph10/0 qc110/10 P10A/110n1;;CSL.2=10,A@110,n1~L14~ph10/0 qc110/10 c120/10 P10A/120n2;;CSL.22=10,A|20,B@210,n1~L20~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CSL.302=10,A|20,B|30,C@310,n1~L26~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;XH0S.1=A@110,n1~L11~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A|20,B@210,n1|220,n2~L25~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61647, 'XH0S', '0') + Cell(61647, 'XH0S', '2') + Cell(61647, 'XH1S', '1') + Cell(61647, 'XH1S', '22') + Cell(61647, 'XH1S', '0') + Cell(61647, 'XH1S', '2') + Cell(61647, 'XHAS', '1') + Cell(61647, 'XHAS', '22') + Cell(61647, 'XHAS', '0') + Cell(61647, 'XHAS', '2'));
        Observer.Expect('cells', 'XH0S.0=A@~L5~ph10/0 x0 qP10A/0;;XH0S.2=A@110,n1|120,n2~L19~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH1S.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10|20,B@210,n1|220,n2~L26~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1S.0=10@~L6~ph10/0 x1 qP10A/0;;XH1S.2=10@110,n1|120,n2~L20~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XHAS.1=@110,n1~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=|20,B@210,n1|220,n2~L24~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=@110,n1|120,n2~L18~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61647, 'XH0B', '1') + Cell(61647, 'XH0B', '22') + Cell(61647, 'XH0B', '0') + Cell(61647, 'XH0B', '2') + Cell(61647, 'XH1B', '1') + Cell(61647, 'XH1B', '22') + Cell(61647, 'XH1B', '0') + Cell(61647, 'XH1B', '2') + Cell(61647, 'XH0Q', '1') + Cell(61647, 'XH0Q', '22'));
        Observer.Expect('cells', 'XH0B.1=@110,n1~L10~ph10/0 x0 qc110/10 P10A/110n1;;XH0B.22=|20,B@210,n1|220,n2~L24~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=@~L4~ph10/0 x0 qP10A/0;;XH0B.2=@110,n1|120,n2~L18~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH1B.1=10@110,n1~L12~ph10/0 x1 qc110/10 P10A/110n1;;XH1B.22=10|20,B@210,n1|220,n2~L26~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10@~L6~ph10/0 x1 qP10A/0;;XH1B.2=10@110,n1|120,n2~L20~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61647, 'XH0Q', '0') + Cell(61647, 'XH0Q', '2') + Cell(61647, 'XH1Q', '1') + Cell(61647, 'XH1Q', '22') + Cell(61647, 'XH1Q', '0') + Cell(61647, 'XH1Q', '2') + Cell(61647, 'XC0S', '1') + Cell(61647, 'XC0S', '22') + Cell(61647, 'XC0S', '0') + Cell(61647, 'XC0S', '2'));
        Observer.Expect('cells', 'XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH1Q.1=10~L5~ph10/0 x1 ;;XH1Q.22=10~L5~ph10/0 x1 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.2=10~L5~ph10/0 x1 ;;XC0S.1=10,A@n1~L10~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A|20,B@n1|220,n2~L24~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A@~L8~ph10/0 qP10A/0;;XC0S.2=10,A@n1|120,n2~L18~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61647, 'XC1S', '1') + Cell(61647, 'XC1S', '22') + Cell(61647, 'XC1S', '0') + Cell(61647, 'XC1S', '2') + Cell(61647, 'XCAS', '1') + Cell(61647, 'XCAS', '22') + Cell(61647, 'XCAS', '0') + Cell(61647, 'XCAS', '2') + Cell(61647, 'XC0B', '1') + Cell(61647, 'XC0B', '22'));
        Observer.Expect('cells', 'XC1S.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A|20,B@210|220,n2~L25~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A@~L8~ph10/0 qP10A/0;;XC1S.2=10,A@110|120,n2~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A|20,B@|220,n2~L22~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A@~L8~ph10/0 qP10A/0;;XCAS.2=10,A@|120,n2~L16~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A|20,B@|220,n2~L22~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61647, 'XC0B', '0') + Cell(61647, 'XC0B', '2') + Cell(61647, 'XC1B', '1') + Cell(61647, 'XC1B', '22') + Cell(61647, 'XC1B', '0') + Cell(61647, 'XC1B', '2') + Cell(61647, 'XC0Q', '1') + Cell(61647, 'XC0Q', '22') + Cell(61647, 'XC0Q', '0') + Cell(61647, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.0=10,A@~L8~ph10/0 qP10A/0;;XC0B.2=10,A@|120,n2~L16~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC1B.1=10,A@110~L11~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A|20,B@210|220,n2~L25~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.0=10,A@~L8~ph10/0 qP10A/0;;XC1B.2=10,A@110|120,n2~L19~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC0Q.1=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.22=10,A|20,B~L13~ph10/0 h20/0 qc210/20 x0 ;;XC0Q.0=10,A@~L8~ph10/0 qP10A/0;;XC0Q.2=10,A~L7~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLVT_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61647, 'XC1Q', '1') + Cell(61647, 'XC1Q', '22') + Cell(61647, 'XC1Q', '0') + Cell(61647, 'XC1Q', '2'));
        Observer.Expect('cells', 'XC1Q.1=10,A@110~L11~ph10/0 qc110/10 x1 ;;XC1Q.22=10,A|20,B@210~L17~ph10/0 h20/0 qc210/20 x1 ;;XC1Q.0=10,A@~L8~ph10/0 qP10A/0;;XC1Q.2=10,A@110~L11~ph10/0 qc110/10 x1 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61648, 'HSL', '1') + Cell(61648, 'HSL', '2') + Cell(61648, 'HSL', '22') + Cell(61648, 'HSL', '302') + Cell(61648, 'CSL', '1') + Cell(61648, 'CSL', '2') + Cell(61648, 'CSL', '22') + Cell(61648, 'CSL', '302') + Cell(61648, 'XH0S', '1') + Cell(61648, 'XH0S', '22'));
        Observer.Expect('cells', 'HSL.1=@110  n1  ~L13~ph10/0 qc110/10 P10A/110n1;;HSL.2=@110  n1  |120  n2  ~L24~ph10/0 qc110/10 c120/10 P10A/120n2;;HSL.22=10   A   @210  n1  |220  n2  ~L33~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;HSL.302=10   A   |20   B   @310  n1  |320  n2  ~L44~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;CSL.1=10   A   @~L13~ph10/0 qc110/10 P10A/110n1;;CSL.2=10   A   @110  n1  ~L22~ph10/0 qc110/10 c120/10 P10A/120n2;;CSL.22=10   A   |20   B   @210  n1  ~L33~ph10/0 h20/0 qc210/20 c220/20 P20B/220n2;;CSL.302=10   A   |20   B   |30   C   @310  n1  ~L44~ph10/0 h20/0 h30/0 qc310/30 c320/30 P30C/320n2;;XH0S.1=A   @110  n1  ~L17~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A   |20   B   @210  n1  |220  n2  ~L39~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61648, 'XH0S', '0') + Cell(61648, 'XH0S', '2') + Cell(61648, 'XH1S', '1') + Cell(61648, 'XH1S', '22') + Cell(61648, 'XH1S', '0') + Cell(61648, 'XH1S', '2') + Cell(61648, 'XHAS', '1') + Cell(61648, 'XHAS', '22') + Cell(61648, 'XHAS', '0') + Cell(61648, 'XHAS', '2'));
        Observer.Expect('cells', 'XH0S.0=A   @~L8~ph10/0 x0 qP10A/0;;XH0S.2=A   @110  n1  |120  n2  ~L28~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH1S.1=10   @110  n1  ~L18~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10   |20   B   @210  n1  |220  n2  ~L40~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1S.0=10   @~L9~ph10/0 x1 qP10A/0;;XH1S.2=10   @110  n1  |120  n2  ~L29~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XHAS.1=@110  n1  ~L13~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=|20   B   @210  n1  |220  n2  ~L35~ph10/0 x0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=@110  n1  |120  n2  ~L24~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61648, 'XH0B', '1') + Cell(61648, 'XH0B', '22') + Cell(61648, 'XH0B', '0') + Cell(61648, 'XH0B', '2') + Cell(61648, 'XH1B', '1') + Cell(61648, 'XH1B', '22') + Cell(61648, 'XH1B', '0') + Cell(61648, 'XH1B', '2') + Cell(61648, 'XH0Q', '1') + Cell(61648, 'XH0Q', '22'));
        Observer.Expect('cells', 'XH0B.1=@110  n1  ~L13~ph10/0 x0 qc110/10 P10A/110n1;;XH0B.22=|20   B   @210  n1  |220  n2  ~L35~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=@~L4~ph10/0 x0 qP10A/0;;XH0B.2=@110  n1  |120  n2  ~L24~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH1B.1=10   @110  n1  ~L18~ph10/0 x1 qc110/10 P10A/110n1;;XH1B.22=10   |20   B   @210  n1  |220  n2  ~L40~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10   @~L9~ph10/0 x1 qP10A/0;;XH1B.2=10   @110  n1  |120  n2  ~L29~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61648, 'XH0Q', '0') + Cell(61648, 'XH0Q', '2') + Cell(61648, 'XH1Q', '1') + Cell(61648, 'XH1Q', '22') + Cell(61648, 'XH1Q', '0') + Cell(61648, 'XH1Q', '2') + Cell(61648, 'XC0S', '1') + Cell(61648, 'XC0S', '22') + Cell(61648, 'XC0S', '0') + Cell(61648, 'XC0S', '2'));
        Observer.Expect('cells', 'XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH1Q.1=10   ~L8~ph10/0 x1 ;;XH1Q.22=10   ~L8~ph10/0 x1 ;;XH1Q.0=10   ~L8~ph10/0 x1 ;;XH1Q.2=10   ~L8~ph10/0 x1 ;;XC0S.1=10   A   @n1  ~L17~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10   A   |20   B   @n1  |220  n2  ~L39~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10   A   @~L13~ph10/0 qP10A/0;;XC0S.2=10   A   @n1  |120  n2  ~L28~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61648, 'XC1S', '1') + Cell(61648, 'XC1S', '22') + Cell(61648, 'XC1S', '0') + Cell(61648, 'XC1S', '2') + Cell(61648, 'XCAS', '1') + Cell(61648, 'XCAS', '22') + Cell(61648, 'XCAS', '0') + Cell(61648, 'XCAS', '2') + Cell(61648, 'XC0B', '1') + Cell(61648, 'XC0B', '22'));
        Observer.Expect('cells', 'XC1S.1=10   A   @110  ~L18~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10   A   |20   B   @210  |220  n2  ~L40~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10   A   @~L13~ph10/0 qP10A/0;;XC1S.2=10   A   @110  |120  n2  ~L29~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XCAS.1=10   A   @~L13~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10   A   |20   B   @|220  n2  ~L35~ph10/0 h20/0 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10   A   @~L13~ph10/0 qP10A/0;;XCAS.2=10   A   @|120  n2  ~L24~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XC0B.1=10   A   @~L13~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10   A   |20   B   @|220  n2  ~L35~ph10/0 h20/0 qc210/20 x0 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61648, 'XC0B', '0') + Cell(61648, 'XC0B', '2') + Cell(61648, 'XC1B', '1') + Cell(61648, 'XC1B', '22') + Cell(61648, 'XC1B', '0') + Cell(61648, 'XC1B', '2') + Cell(61648, 'XC0Q', '1') + Cell(61648, 'XC0Q', '22') + Cell(61648, 'XC0Q', '0') + Cell(61648, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.0=10   A   @~L13~ph10/0 qP10A/0;;XC0B.2=10   A   @|120  n2  ~L24~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC1B.1=10   A   @110  ~L18~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10   A   |20   B   @210  |220  n2  ~L40~ph10/0 h20/0 qc210/20 x1 c220/20 P20B/220n2;;XC1B.0=10   A   @~L13~ph10/0 qP10A/0;;XC1B.2=10   A   @110  |120  n2  ~L29~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC0Q.1=10   A   ~L12~ph10/0 qc110/10 x0 ;;XC0Q.22=10   A   |20   B   ~L23~ph10/0 h20/0 qc210/20 x0 ;;XC0Q.0=10   A   @~L13~ph10/0 qP10A/0;;XC0Q.2=10   A   ~L12~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2SLFF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61648, 'XC1Q', '1') + Cell(61648, 'XC1Q', '22') + Cell(61648, 'XC1Q', '0') + Cell(61648, 'XC1Q', '2'));
        Observer.Expect('cells', 'XC1Q.1=10   A   @110  ~L18~ph10/0 qc110/10 x1 ;;XC1Q.22=10   A   |20   B   @210  ~L29~ph10/0 h20/0 qc210/20 x1 ;;XC1Q.0=10   A   @~L13~ph10/0 qP10A/0;;XC1Q.2=10   A   @110  ~L18~ph10/0 qc110/10 x1 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61649, 'HSL', '1') + Cell(61649, 'HSL', '2') + Cell(61649, 'HSL', '22') + Cell(61649, 'HSL', '302') + Cell(61649, 'CSL', '1') + Cell(61649, 'CSL', '2') + Cell(61649, 'CSL', '22') + Cell(61649, 'CSL', '302') + Cell(61649, 'XH0S', '1') + Cell(61649, 'XH0S', '22'));
        Observer.Expect('cells', 'HSL.1=~L3~ph10/0 P10A/0;;HSL.2=~L3~ph10/0 P10A/0;;HSL.22=10,A,110,n1|120,n2@~L23~ph10/0 qc110/10 c120/10 h20/120 P20B/120n2;;HSL.302=10,A,110,n1|120,n2|130,n3@|20,B,@~L39~ph10/0 qc110/10 c120/10 c130/10 h20/130 qh30/130 P30C/130n3;;CSL.1=10,A,@~L9~ph10/0 qc110/10 P10A/110n1;;CSL.2=10,A,110,n1@~L15~ph10/0 qc110/10 c120/10 P10A/120n2;;CSL.22=10,A,110,n1@|20,B,210,n1@~L29~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;CSL.302=10,A,110,n1|120,n2@|20,B,@|30,C,310,n1@~L45~ph10/0 qc110/10 c120/10 c130/10 h20/130 qh30/130 qc310/30 c320/30 P30C/320n2;;XH0S.1=A,110,n1@~L12~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A,110,n1|120,n2@|20,B,210,n1|220,n2@~L42~ph10/0 x0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61649, 'XH0S', '0') + Cell(61649, 'XH0S', '2') + Cell(61649, 'XH1S', '1') + Cell(61649, 'XH1S', '22') + Cell(61649, 'XH1S', '0') + Cell(61649, 'XH1S', '2') + Cell(61649, 'XHAS', '1') + Cell(61649, 'XHAS', '22') + Cell(61649, 'XHAS', '0') + Cell(61649, 'XHAS', '2'));
        Observer.Expect('cells', 'XH0S.0=A,@~L6~ph10/0 x0 qP10A/0;;XH0S.2=A,110,n1|120,n2@~L20~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH1S.1=10,110,n1@~L13~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10,110,n1|120,n2@|20,B,210,n1|220,n2@~L43~ph10/0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH1S.0=10,@~L7~ph10/0 x1 qP10A/0;;XH1S.2=10,110,n1|120,n2@~L21~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XHAS.1=110,n1@~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=110,n1|120,n2@|20,B,210,n1|220,n2@~L40~ph10/0 x0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=110,n1|120,n2@~L18~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61649, 'XH0B', '1') + Cell(61649, 'XH0B', '22') + Cell(61649, 'XH0B', '0') + Cell(61649, 'XH0B', '2') + Cell(61649, 'XH1B', '1') + Cell(61649, 'XH1B', '22') + Cell(61649, 'XH1B', '0') + Cell(61649, 'XH1B', '2') + Cell(61649, 'XH0Q', '1') + Cell(61649, 'XH0Q', '22'));
        Observer.Expect('cells', 'XH0B.1=~L3~ph10/0 x0 P10A/0;;XH0B.22=|20,B,210,n1|220,n2@~L25~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.2=~L3~ph10/0 x0 P10A/0;;XH1B.1=10~L5~ph10/0 x1 P10A/0;;XH1B.22=10|20,B,210,n1|220,n2@~L27~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.2=10~L5~ph10/0 x1 P10A/0;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61649, 'XH0Q', '0') + Cell(61649, 'XH0Q', '2') + Cell(61649, 'XH1Q', '1') + Cell(61649, 'XH1Q', '22') + Cell(61649, 'XH1Q', '0') + Cell(61649, 'XH1Q', '2') + Cell(61649, 'XC0S', '1') + Cell(61649, 'XC0S', '22') + Cell(61649, 'XC0S', '0') + Cell(61649, 'XC0S', '2'));
        Observer.Expect('cells', 'XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH1Q.1=10~L5~ph10/0 x1 ;;XH1Q.22=10~L5~ph10/0 x1 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.2=10~L5~ph10/0 x1 ;;XC0S.1=10,A,n1@~L11~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A,n1|120,n2@|20,B,n1|220,n2@~L37~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A,@~L9~ph10/0 qP10A/0;;XC0S.2=10,A,n1|120,n2@~L19~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61649, 'XC1S', '1') + Cell(61649, 'XC1S', '22') + Cell(61649, 'XC1S', '0') + Cell(61649, 'XC1S', '2') + Cell(61649, 'XCAS', '1') + Cell(61649, 'XCAS', '22') + Cell(61649, 'XCAS', '0') + Cell(61649, 'XCAS', '2') + Cell(61649, 'XC0B', '1') + Cell(61649, 'XC0B', '22'));
        Observer.Expect('cells', 'XC1S.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A,110|120,n2@|20,B,210|220,n2@~L39~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A,@~L9~ph10/0 qP10A/0;;XC1S.2=10,A,110|120,n2@~L20~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A|120,n2@|20,B|220,n2@~L31~ph10/0 qc110/10 x0 x1 c120/10 h20/120 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A,@~L9~ph10/0 qP10A/0;;XCAS.2=10,A|120,n2@~L16~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A|120,n2@|20,B|220,n2@~L31~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61649, 'XC0B', '0') + Cell(61649, 'XC0B', '2') + Cell(61649, 'XC1B', '1') + Cell(61649, 'XC1B', '22') + Cell(61649, 'XC1B', '0') + Cell(61649, 'XC1B', '2') + Cell(61649, 'XC0Q', '1') + Cell(61649, 'XC0Q', '22') + Cell(61649, 'XC0Q', '0') + Cell(61649, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.0=10,A,@~L9~ph10/0 qP10A/0;;XC0B.2=10,A|120,n2@~L16~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC1B.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A,110|120,n2@|20,B,210|220,n2@~L39~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1B.0=10,A,@~L9~ph10/0 qP10A/0;;XC1B.2=10,A,110|120,n2@~L20~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC0Q.1=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.22=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.0=10,A,@~L9~ph10/0 qP10A/0;;XC0Q.2=10,A~L7~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVF_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61649, 'XC1Q', '1') + Cell(61649, 'XC1Q', '22') + Cell(61649, 'XC1Q', '0') + Cell(61649, 'XC1Q', '2'));
        Observer.Expect('cells', 'XC1Q.1=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.22=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.0=10,A,@~L9~ph10/0 qP10A/0;;XC1Q.2=10,A,110~L11~ph10/0 qc110/10 x1 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVT_UZUZ_Data0_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61650, 'HSL', '1') + Cell(61650, 'HSL', '2') + Cell(61650, 'HSL', '22') + Cell(61650, 'HSL', '302') + Cell(61650, 'CSL', '1') + Cell(61650, 'CSL', '2') + Cell(61650, 'CSL', '22') + Cell(61650, 'CSL', '302') + Cell(61650, 'XH0S', '1') + Cell(61650, 'XH0S', '22'));
        Observer.Expect('cells', 'HSL.1=~L3~ph10/0 P10A/0;;HSL.2=~L3~ph10/0 P10A/0;;HSL.22=10,A,110,n1|120,n2@~L23~ph10/0 qc110/10 c120/10 h20/120 P20B/120n2;;HSL.302=10,A,110,n1|120,n2|130,n3@|20,B,@~L39~ph10/0 qc110/10 c120/10 c130/10 h20/130 qh30/130 P30C/130n3;;CSL.1=10,A,@~L9~ph10/0 qc110/10 P10A/110n1;;CSL.2=10,A,110,n1@~L15~ph10/0 qc110/10 c120/10 P10A/120n2;;CSL.22=10,A,110,n1@|20,B,210,n1@~L29~ph10/0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;CSL.302=10,A,110,n1|120,n2@|20,B,@|30,C,310,n1@~L45~ph10/0 qc110/10 c120/10 c130/10 h20/130 qh30/130 qc310/30 c320/30 P30C/320n2;;XH0S.1=A,110,n1@~L12~ph10/0 x0 qc110/10 P10A/110n1;;XH0S.22=A,110,n1|120,n2@|20,B,210,n1|220,n2@~L42~ph10/0 x0 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVT_UZUZ_Data1_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61650, 'XH0S', '0') + Cell(61650, 'XH0S', '2') + Cell(61650, 'XH1S', '1') + Cell(61650, 'XH1S', '22') + Cell(61650, 'XH1S', '0') + Cell(61650, 'XH1S', '2') + Cell(61650, 'XHAS', '1') + Cell(61650, 'XHAS', '22') + Cell(61650, 'XHAS', '0') + Cell(61650, 'XHAS', '2'));
        Observer.Expect('cells', 'XH0S.0=A,@~L6~ph10/0 x0 qP10A/0;;XH0S.2=A,110,n1|120,n2@~L20~ph10/0 x0 qc110/10 c120/10 P10A/120n2;;XH1S.1=10,110,n1@~L13~ph10/0 x1 qc110/10 P10A/110n1;;XH1S.22=10,110,n1|120,n2@|20,B,210,n1|220,n2@~L43~ph10/0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XH1S.0=10,@~L7~ph10/0 x1 qP10A/0;;XH1S.2=10,110,n1|120,n2@~L21~ph10/0 x1 qc110/10 c120/10 P10A/120n2;;XHAS.1=110,n1@~L10~ph10/0 x0 x1 qc110/10 P10A/110n1;;XHAS.22=110,n1|120,n2@|20,B,210,n1|220,n2@~L40~ph10/0 x0 x1 qc110/10 c120/10 h20/120 qc210/20 c220/20 P20B/220n2;;XHAS.0=@~L4~ph10/0 x0 x1 qP10A/0;;XHAS.2=110,n1|120,n2@~L18~ph10/0 x0 x1 qc110/10 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVT_UZUZ_Data2_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61650, 'XH0B', '1') + Cell(61650, 'XH0B', '22') + Cell(61650, 'XH0B', '0') + Cell(61650, 'XH0B', '2') + Cell(61650, 'XH1B', '1') + Cell(61650, 'XH1B', '22') + Cell(61650, 'XH1B', '0') + Cell(61650, 'XH1B', '2') + Cell(61650, 'XH0Q', '1') + Cell(61650, 'XH0Q', '22'));
        Observer.Expect('cells', 'XH0B.1=~L3~ph10/0 x0 P10A/0;;XH0B.22=|20,B,210,n1|220,n2@~L25~ph10/0 x0 h20/0 qc210/20 c220/20 P20B/220n2;;XH0B.0=~L3~ph10/0 x0 P10A/0;;XH0B.2=~L3~ph10/0 x0 P10A/0;;XH1B.1=10~L5~ph10/0 x1 P10A/0;;XH1B.22=10|20,B,210,n1|220,n2@~L27~ph10/0 x1 h20/0 qc210/20 c220/20 P20B/220n2;;XH1B.0=10~L5~ph10/0 x1 P10A/0;;XH1B.2=10~L5~ph10/0 x1 P10A/0;;XH0Q.1=~L3~ph10/0 x0 ;;XH0Q.22=~L3~ph10/0 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVT_UZUZ_Data3_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61650, 'XH0Q', '0') + Cell(61650, 'XH0Q', '2') + Cell(61650, 'XH1Q', '1') + Cell(61650, 'XH1Q', '22') + Cell(61650, 'XH1Q', '0') + Cell(61650, 'XH1Q', '2') + Cell(61650, 'XC0S', '1') + Cell(61650, 'XC0S', '22') + Cell(61650, 'XC0S', '0') + Cell(61650, 'XC0S', '2'));
        Observer.Expect('cells', 'XH0Q.0=~L3~ph10/0 x0 ;;XH0Q.2=~L3~ph10/0 x0 ;;XH1Q.1=10~L5~ph10/0 x1 ;;XH1Q.22=10~L5~ph10/0 x1 ;;XH1Q.0=10~L5~ph10/0 x1 ;;XH1Q.2=10~L5~ph10/0 x1 ;;XC0S.1=10,A,n1@~L11~ph10/0 qc110/10 x0 P10A/110n1;;XC0S.22=10,A,n1|120,n2@|20,B,n1|220,n2@~L37~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;XC0S.0=10,A,@~L9~ph10/0 qP10A/0;;XC0S.2=10,A,n1|120,n2@~L19~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVT_UZUZ_Data4_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61650, 'XC1S', '1') + Cell(61650, 'XC1S', '22') + Cell(61650, 'XC1S', '0') + Cell(61650, 'XC1S', '2') + Cell(61650, 'XCAS', '1') + Cell(61650, 'XCAS', '22') + Cell(61650, 'XCAS', '0') + Cell(61650, 'XCAS', '2') + Cell(61650, 'XC0B', '1') + Cell(61650, 'XC0B', '22'));
        Observer.Expect('cells', 'XC1S.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1S.22=10,A,110|120,n2@|20,B,210|220,n2@~L39~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1S.0=10,A,@~L9~ph10/0 qP10A/0;;XC1S.2=10,A,110|120,n2@~L20~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XCAS.1=10,A@~L8~ph10/0 qc110/10 x0 x1 P10A/110n1;;XCAS.22=10,A|120,n2@|20,B|220,n2@~L31~ph10/0 qc110/10 x0 x1 c120/10 h20/120 qc210/20 x0 x1 c220/20 P20B/220n2;;XCAS.0=10,A,@~L9~ph10/0 qP10A/0;;XCAS.2=10,A|120,n2@~L16~ph10/0 qc110/10 x0 x1 c120/10 P10A/120n2;;XC0B.1=10,A@~L8~ph10/0 qc110/10 x0 P10A/110n1;;XC0B.22=10,A|120,n2@|20,B|220,n2@~L31~ph10/0 qc110/10 x0 c120/10 h20/120 qc210/20 x0 c220/20 P20B/220n2;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVT_UZUZ_Data5_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61650, 'XC0B', '0') + Cell(61650, 'XC0B', '2') + Cell(61650, 'XC1B', '1') + Cell(61650, 'XC1B', '22') + Cell(61650, 'XC1B', '0') + Cell(61650, 'XC1B', '2') + Cell(61650, 'XC0Q', '1') + Cell(61650, 'XC0Q', '22') + Cell(61650, 'XC0Q', '0') + Cell(61650, 'XC0Q', '2'));
        Observer.Expect('cells', 'XC0B.0=10,A,@~L9~ph10/0 qP10A/0;;XC0B.2=10,A|120,n2@~L16~ph10/0 qc110/10 x0 c120/10 P10A/120n2;;XC1B.1=10,A,110@~L12~ph10/0 qc110/10 x1 P10A/110n1;;XC1B.22=10,A,110|120,n2@|20,B,210|220,n2@~L39~ph10/0 qc110/10 x1 c120/10 h20/120 qc210/20 x1 c220/20 P20B/220n2;;XC1B.0=10,A,@~L9~ph10/0 qP10A/0;;XC1B.2=10,A,110|120,n2@~L20~ph10/0 qc110/10 x1 c120/10 P10A/120n2;;XC0Q.1=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.22=10,A~L7~ph10/0 qc110/10 x0 ;;XC0Q.0=10,A,@~L9~ph10/0 qP10A/0;;XC0Q.2=10,A~L7~ph10/0 qc110/10 x0 ;;');
        Observer.Verify();
    end;

    [Test]
    procedure S2NLVT_UZUZ_Data6_ExportsMeasuredText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cells', Cell(61650, 'XC1Q', '1') + Cell(61650, 'XC1Q', '22') + Cell(61650, 'XC1Q', '0') + Cell(61650, 'XC1Q', '2'));
        Observer.Expect('cells', 'XC1Q.1=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.22=10,A,110~L11~ph10/0 qc110/10 x1 ;;XC1Q.0=10,A,@~L9~ph10/0 qP10A/0;;XC1Q.2=10,A,110~L11~ph10/0 qc110/10 x1 ;;');
        Observer.Verify();
    end;

    local procedure Cell(Port: Integer; Mode: Text; Data: Text): Text
var
        S: Codeunit "XTSS State";
    begin
        exit(S.RunCell(Port, Mode, Data) + ';;');
    end;
}
