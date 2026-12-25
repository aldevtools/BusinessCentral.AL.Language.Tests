// CLAIM: a FixedText export whose triggers write the record of its table element, or other rows of the table, gives the measured
// text, trigger order and table rows, as the same VariableText port does.
// Each cell is "<place><turn>=<exported>~<records OnAfterGetRecord saw, a or l, and the one of OnPostXmlPort, o>~<Ids in the table afterwards>;;":
// place AG (OnAfterGetRecord), F0 or F1 (OnBeforePassField of the first or second column), LG, L0, L1 the same of the second
// element; turn 1, 2 (that record), E (every record) or S (the action before + at record 1, the one after it at record 2).
codeunit 61938 "LT XTF Write Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Variable_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'FOWN', 'AG', '1', false);
        R += S.RunCell('One V', 'FOWN', 'AG', '2', false);
        R += S.RunCell('One V', 'FOWN', 'AG', 'E', false);
        R += S.RunCell('One V', 'FOWN', 'F0', '1', false);
        R += S.RunCell('One V', 'FOWN', 'F0', '2', false);
        R += S.RunCell('One V', 'FOWN', 'F0', 'E', false);
        R += S.RunCell('One V', 'FOWN', 'F1', '1', false);
        R += S.RunCell('One V', 'FOWN', 'F1', '2', false);
        R += S.RunCell('One V', 'FOWN', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o10~10 20 30;;AG2=10,A!20,B~a10 a20 o20~10 20 30;;AGE=10,A~a10 o10~10 20 30;;F01=10,A~a10 o10~10 20 30;;F02=10,A!20,B~a10 a20 o20~10 20 30;;F0E=10,A~a10 o10~10 20 30;;F11=10,A~a10 o10~10 20 30;;F12=10,A!20,B~a10 a20 o20~10 20 30;;F1E=10,A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_F30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'F30', 'AG', '1', false);
        R += S.RunCell('One V', 'F30', 'AG', '2', false);
        R += S.RunCell('One V', 'F30', 'AG', 'E', false);
        R += S.RunCell('One V', 'F30', 'F0', '1', false);
        R += S.RunCell('One V', 'F30', 'F0', '2', false);
        R += S.RunCell('One V', 'F30', 'F0', 'E', false);
        R += S.RunCell('One V', 'F30', 'F1', '1', false);
        R += S.RunCell('One V', 'F30', 'F1', '2', false);
        R += S.RunCell('One V', 'F30', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!30,C~a10 a30 o30~10 20 30;;AG2=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;AGE=10,A!30,C~a10 a30 o30~10 20 30;;F01=10,A!30,C~a10 a30 o30~10 20 30;;F02=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F0E=10,A!30,C~a10 a30 o30~10 20 30;;F11=10,A!30,C~a10 a30 o30~10 20 30;;F12=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F1E=10,A!30,C~a10 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_FNOT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'FNOT', 'AG', '1', false);
        R += S.RunCell('One V', 'FNOT', 'AG', '2', false);
        R += S.RunCell('One V', 'FNOT', 'AG', 'E', false);
        R += S.RunCell('One V', 'FNOT', 'F0', '1', false);
        R += S.RunCell('One V', 'FNOT', 'F0', '2', false);
        R += S.RunCell('One V', 'FNOT', 'F0', 'E', false);
        R += S.RunCell('One V', 'FNOT', 'F1', '1', false);
        R += S.RunCell('One V', 'FNOT', 'F1', '2', false);
        R += S.RunCell('One V', 'FNOT', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!30,C~a10 a30 o30~10 20 30;;AG2=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;AGE=10,A!30,C~a10 a30 o30~10 20 30;;F01=10,A!30,C~a10 a30 o30~10 20 30;;F02=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F0E=10,A!30,C~a10 a30 o30~10 20 30;;F11=10,A!30,C~a10 a30 o30~10 20 30;;F12=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F1E=10,A!30,C~a10 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'FALL', 'AG', '1', false);
        R += S.RunCell('One V', 'FALL', 'AG', '2', false);
        R += S.RunCell('One V', 'FALL', 'AG', 'E', false);
        R += S.RunCell('One V', 'FALL', 'F0', '1', false);
        R += S.RunCell('One V', 'FALL', 'F0', '2', false);
        R += S.RunCell('One V', 'FALL', 'F0', 'E', false);
        R += S.RunCell('One V', 'FALL', 'F1', '1', false);
        R += S.RunCell('One V', 'FALL', 'F1', '2', false);
        R += S.RunCell('One V', 'FALL', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;AG2=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;AGE=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F01=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F02=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F0E=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F11=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F12=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F1E=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'MARK', 'AG', '1', false);
        R += S.RunCell('One V', 'MARK', 'AG', '2', false);
        R += S.RunCell('One V', 'MARK', 'AG', 'E', false);
        R += S.RunCell('One V', 'MARK', 'F0', '1', false);
        R += S.RunCell('One V', 'MARK', 'F0', '2', false);
        R += S.RunCell('One V', 'MARK', 'F0', 'E', false);
        R += S.RunCell('One V', 'MARK', 'F1', '1', false);
        R += S.RunCell('One V', 'MARK', 'F1', '2', false);
        R += S.RunCell('One V', 'MARK', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o10~10 20 30;;AG2=10,A!20,B~a10 a20 o20~10 20 30;;AGE=10,A~a10 o10~10 20 30;;F01=10,A~a10 o10~10 20 30;;F02=10,A!20,B~a10 a20 o20~10 20 30;;F0E=10,A~a10 o10~10 20 30;;F11=10,A~a10 o10~10 20 30;;F12=10,A!20,B~a10 a20 o20~10 20 30;;F1E=10,A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_NEXT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'NEXT', 'AG', '1', false);
        R += S.RunCell('One V', 'NEXT', 'AG', '2', false);
        R += S.RunCell('One V', 'NEXT', 'AG', 'E', false);
        R += S.RunCell('One V', 'NEXT', 'F0', '1', false);
        R += S.RunCell('One V', 'NEXT', 'F0', '2', false);
        R += S.RunCell('One V', 'NEXT', 'F0', 'E', false);
        R += S.RunCell('One V', 'NEXT', 'F1', '1', false);
        R += S.RunCell('One V', 'NEXT', 'F1', '2', false);
        R += S.RunCell('One V', 'NEXT', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=20,B!30,C~a10 a30 o30~10 20 30;;AG2=10,A!30,C~a10 a20 o30~10 20 30;;AGE=20,B!30,C~a10 a30 o30~10 20 30;;F01=20,B!30,C~a10 a30 o30~10 20 30;;F02=10,A!30,C~a10 a20 o30~10 20 30;;F0E=20,B!30,C~a10 a30 o30~10 20 30;;F11=10,B!30,C~a10 a30 o30~10 20 30;;F12=10,A!20,C~a10 a20 o30~10 20 30;;F1E=10,B!30,C~a10 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_COMPANY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'COMPANY', 'AG', '1', false);
        R += S.RunCell('One V', 'COMPANY', 'AG', '2', false);
        R += S.RunCell('One V', 'COMPANY', 'AG', 'E', false);
        R += S.RunCell('One V', 'COMPANY', 'F0', '1', false);
        R += S.RunCell('One V', 'COMPANY', 'F0', '2', false);
        R += S.RunCell('One V', 'COMPANY', 'F0', 'E', false);
        R += S.RunCell('One V', 'COMPANY', 'F1', '1', false);
        R += S.RunCell('One V', 'COMPANY', 'F1', '2', false);
        R += S.RunCell('One V', 'COMPANY', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;AG2=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;AGE=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F01=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F02=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F0E=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F11=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F12=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;F1E=10,A!20,B!30,C~a10 a20 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DELOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DELOWN', 'AG', '1', false);
        R += S.RunCell('One V', 'DELOWN', 'AG', '2', false);
        R += S.RunCell('One V', 'DELOWN', 'AG', 'E', false);
        R += S.RunCell('One V', 'DELOWN', 'F0', '1', false);
        R += S.RunCell('One V', 'DELOWN', 'F0', '2', false);
        R += S.RunCell('One V', 'DELOWN', 'F0', 'E', false);
        R += S.RunCell('One V', 'DELOWN', 'F1', '1', false);
        R += S.RunCell('One V', 'DELOWN', 'F1', '2', false);
        R += S.RunCell('One V', 'DELOWN', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C~a10 a20 a30 o30~20 30;;AG2=10,A!20,B!30,C~a10 a20 a30 o30~10 30;;AGE=10,A!20,B!30,C~a10 a20 a30 o30~;;F01=10,A!20,B!30,C~a10 a20 a30 o30~20 30;;F02=10,A!20,B!30,C~a10 a20 a30 o30~10 30;;F0E=10,A!20,B!30,C~a10 a20 a30 o30~;;F11=10,A!20,B!30,C~a10 a20 a30 o30~20 30;;F12=10,A!20,B!30,C~a10 a20 a30 o30~10 30;;F1E=10,A!20,B!30,C~a10 a20 a30 o30~;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20', 'AG', '1', false);
        R += S.RunCell('One V', 'DEL20', 'F0', '1', false);
        R += S.RunCell('One V', 'DEL20', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!30,C~a10 a30 o30~10 30;;F01=10,A!30,C~a10 a30 o30~10 30;;F11=10,A!30,C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+FOWN', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+FOWN', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+FOWN', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!30,C~a10 a30 o30~10 30;;F0S=10,A!30,C~a10 a30 o30~10 30;;F1S=10,A!30,C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+FALL', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+FALL', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+FALL', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!30,C~a10 a30 o30~10 30;;F0S=10,A!30,C~a10 a30 o30~10 30;;F1S=10,A!30,C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+HIGH', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+HIGH', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+HIGH', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!1030,C~a10 a30 o1030~10 30;;F0S=10,A!1030,C~a10 a30 o1030~10 30;;F1S=10,A!30,C~a10 a30 o1030~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+TO10', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+TO10', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+TO10', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!10,C!30,C~a10 a30 a30 o30~10 30;;F0S=10,A!10,C!30,C~a10 a30 a30 o30~10 30;;F1S=10,A!30,C!30,C~a10 a30 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+TO30', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+TO30', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+TO30', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!30,C~a10 a30 o30~10 30;;F0S=10,A!30,C~a10 a30 o30~10 30;;F1S=10,A!30,C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+DESC', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+DESC', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+DESC', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!30,C!10,A~a10 a30 a10 o10~10 30;;F0S=10,A!30,C!10,A~a10 a30 a10 o10~10 30;;F1S=10,A!30,C!10,A~a10 a30 a10 o10~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+KEY', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+KEY', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+KEY', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!30,C!10,A~a10 a30 a10 o10~10 30;;F0S=10,A!30,C!10,A~a10 a30 a10 o10~10 30;;F1S=10,A!30,C!10,A~a10 a30 a10 o10~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+RENHIGH', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+RENHIGH', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+RENHIGH', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!1030,C~a10 a30 o1030~10 1030;;F0S=10,A!1030,C~a10 a30 o1030~10 1030;;F1S=10,A!30,C~a10 a30 o1030~10 1030;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_DEL20_Then_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'DEL20+MARK', 'AG', 'S', false);
        R += S.RunCell('One V', 'DEL20+MARK', 'F0', 'S', false);
        R += S.RunCell('One V', 'DEL20+MARK', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!30,C~a10 a30 o30~10 30;;F0S=10,A!30,C~a10 a30 o30~10 30;;F1S=10,A!30,C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15', 'AG', '1', false);
        R += S.RunCell('One V', 'INS15', 'F0', '1', false);
        R += S.RunCell('One V', 'INS15', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!15,M!20,B!30,C~a10 a15 a20 a30 o30~10 15 20 30;;F01=10,A!15,M!20,B!30,C~a10 a15 a20 a30 o30~10 15 20 30;;F11=10,A!15,M!20,B!30,C~a10 a15 a20 a30 o30~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+FOWN', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+FOWN', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+FOWN', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!15,M~a10 a15 o15~10 15 20 30;;F0S=10,A!15,M~a10 a15 o15~10 15 20 30;;F1S=10,A!15,M~a10 a15 o15~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+FALL', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+FALL', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+FALL', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!15,M!20,B!30,C~a10 a15 a20 a30 o30~10 15 20 30;;F0S=10,A!15,M!20,B!30,C~a10 a15 a20 a30 o30~10 15 20 30;;F1S=10,A!15,M!20,B!30,C~a10 a15 a20 a30 o30~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+HIGH', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+HIGH', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+HIGH', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!1015,M~a10 a15 o1015~10 15 20 30;;F0S=10,A!1015,M~a10 a15 o1015~10 15 20 30;;F1S=10,A!15,M~a10 a15 o1015~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+TO10', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+TO10', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+TO10', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!10,M!15,M!20,B!30,C~a10 a15 a15 a20 a30 o30~10 15 20 30;;F0S=10,A!10,M!15,M!20,B!30,C~a10 a15 a15 a20 a30 o30~10 15 20 30;;F1S=10,A!15,M!15,M!20,B!30,C~a10 a15 a15 a20 a30 o30~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+TO30', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+TO30', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+TO30', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!30,M~a10 a15 o30~10 15 20 30;;F0S=10,A!30,M~a10 a15 o30~10 15 20 30;;F1S=10,A!15,M~a10 a15 o30~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+DESC', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+DESC', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+DESC', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!15,M!10,A~a10 a15 a10 o10~10 15 20 30;;F0S=10,A!15,M!10,A~a10 a15 a10 o10~10 15 20 30;;F1S=10,A!15,M!10,A~a10 a15 a10 o10~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+KEY', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+KEY', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+KEY', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!15,M~a10 a15 o15~10 15 20 30;;F0S=10,A!15,M~a10 a15 o15~10 15 20 30;;F1S=10,A!15,M~a10 a15 o15~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+RENHIGH', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+RENHIGH', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+RENHIGH', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!1015,M~a10 a15 o1015~10 20 30 1015;;F0S=10,A!1015,M~a10 a15 o1015~10 20 30 1015;;F1S=10,A!15,M~a10 a15 o1015~10 20 30 1015;;');
        Observer.Verify();
    end;

    [Test]
    procedure Variable_INS15_Then_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One V', 'INS15+MARK', 'AG', 'S', false);
        R += S.RunCell('One V', 'INS15+MARK', 'F0', 'S', false);
        R += S.RunCell('One V', 'INS15+MARK', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10,A!15,M~a10 a15 o15~10 15 20 30;;F0S=10,A!15,M~a10 a15 o15~10 15 20 30;;F1S=10,A!15,M~a10 a15 o15~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_NONE()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'NONE', 'AG', '1', false);
        R += S.RunCell('Once V', 'NONE', 'F0', '1', false);
        R += S.RunCell('Once V', 'NONE', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o20~10 20 30;;F01=10,A~a10 o20~10 20 30;;F11=10,A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'HIGH', 'AG', '1', false);
        R += S.RunCell('Once V', 'HIGH', 'F0', '1', false);
        R += S.RunCell('Once V', 'HIGH', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010,A~a10 o1010~10 20 30;;F01=1010,A~a10 o1010~10 20 30;;F11=10,A~a10 o1010~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_ZERO()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'ZERO', 'AG', '1', false);
        R += S.RunCell('Once V', 'ZERO', 'F0', '1', false);
        R += S.RunCell('Once V', 'ZERO', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=0,A~a10 o10~10 20 30;;F01=0,A~a10 o10~10 20 30;;F11=10,A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'TO10', 'AG', '1', false);
        R += S.RunCell('Once V', 'TO10', 'F0', '1', false);
        R += S.RunCell('Once V', 'TO10', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o20~10 20 30;;F01=10,A~a10 o20~10 20 30;;F11=10,A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'TO30', 'AG', '1', false);
        R += S.RunCell('Once V', 'TO30', 'F0', '1', false);
        R += S.RunCell('Once V', 'TO30', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=30,A~a10 o30~10 20 30;;F01=30,A~a10 o30~10 20 30;;F11=10,A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'RENHIGH', 'AG', '1', false);
        R += S.RunCell('Once V', 'RENHIGH', 'F0', '1', false);
        R += S.RunCell('Once V', 'RENHIGH', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010,A~a10 o1010~20 30 1010;;F01=1010,A~a10 o1010~20 30 1010;;F11=10,A~a10 o1010~20 30 1010;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_RENMID()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'RENMID', 'AG', '1', false);
        R += S.RunCell('Once V', 'RENMID', 'F0', '1', false);
        R += S.RunCell('Once V', 'RENMID', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=25,A~a10 o30~20 25 30;;F01=25,A~a10 o30~20 25 30;;F11=10,A~a10 o30~20 25 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_RESET()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'RESET', 'AG', '1', false);
        R += S.RunCell('Once V', 'RESET', 'F0', '1', false);
        R += S.RunCell('Once V', 'RESET', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o20~10 20 30;;F01=10,A~a10 o20~10 20 30;;F11=10,A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'KEY', 'AG', '1', false);
        R += S.RunCell('Once V', 'KEY', 'F0', '1', false);
        R += S.RunCell('Once V', 'KEY', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o10~10 20 30;;F01=10,A~a10 o10~10 20 30;;F11=10,A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'DESC', 'AG', '1', false);
        R += S.RunCell('Once V', 'DESC', 'F0', '1', false);
        R += S.RunCell('Once V', 'DESC', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o10~10 20 30;;F01=10,A~a10 o10~10 20 30;;F11=10,A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_KEYDESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'KEYDESC', 'AG', '1', false);
        R += S.RunCell('Once V', 'KEYDESC', 'F0', '1', false);
        R += S.RunCell('Once V', 'KEYDESC', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o30~10 20 30;;F01=10,A~a10 o30~10 20 30;;F11=10,A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'FOWN', 'AG', '1', false);
        R += S.RunCell('Once V', 'FOWN', 'F0', '1', false);
        R += S.RunCell('Once V', 'FOWN', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o10~10 20 30;;F01=10,A~a10 o10~10 20 30;;F11=10,A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_F30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'F30', 'AG', '1', false);
        R += S.RunCell('Once V', 'F30', 'F0', '1', false);
        R += S.RunCell('Once V', 'F30', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o30~10 20 30;;F01=10,A~a10 o30~10 20 30;;F11=10,A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_FNOT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'FNOT', 'AG', '1', false);
        R += S.RunCell('Once V', 'FNOT', 'F0', '1', false);
        R += S.RunCell('Once V', 'FNOT', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o30~10 20 30;;F01=10,A~a10 o30~10 20 30;;F11=10,A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'FALL', 'AG', '1', false);
        R += S.RunCell('Once V', 'FALL', 'F0', '1', false);
        R += S.RunCell('Once V', 'FALL', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o20~10 20 30;;F01=10,A~a10 o20~10 20 30;;F11=10,A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'MARK', 'AG', '1', false);
        R += S.RunCell('Once V', 'MARK', 'F0', '1', false);
        R += S.RunCell('Once V', 'MARK', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o10~10 20 30;;F01=10,A~a10 o10~10 20 30;;F11=10,A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_NEXT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'NEXT', 'AG', '1', false);
        R += S.RunCell('Once V', 'NEXT', 'F0', '1', false);
        R += S.RunCell('Once V', 'NEXT', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=20,B~a10 o30~10 20 30;;F01=20,B~a10 o30~10 20 30;;F11=10,B~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_COMPANY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'COMPANY', 'AG', '1', false);
        R += S.RunCell('Once V', 'COMPANY', 'F0', '1', false);
        R += S.RunCell('Once V', 'COMPANY', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o20~10 20 30;;F01=10,A~a10 o20~10 20 30;;F11=10,A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_DELOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'DELOWN', 'AG', '1', false);
        R += S.RunCell('Once V', 'DELOWN', 'F0', '1', false);
        R += S.RunCell('Once V', 'DELOWN', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o20~20 30;;F01=10,A~a10 o20~20 30;;F11=10,A~a10 o20~20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_DEL20()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'DEL20', 'AG', '1', false);
        R += S.RunCell('Once V', 'DEL20', 'F0', '1', false);
        R += S.RunCell('Once V', 'DEL20', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o30~10 30;;F01=10,A~a10 o30~10 30;;F11=10,A~a10 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableOnce_INS15()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once V', 'INS15', 'AG', '1', false);
        R += S.RunCell('Once V', 'INS15', 'F0', '1', false);
        R += S.RunCell('Once V', 'INS15', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A~a10 o15~10 15 20 30;;F01=10,A~a10 o15~10 15 20 30;;F11=10,A~a10 o15~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_NONE()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'NONE', 'AG', '1', false);
        R += S.RunCell('Two V', 'NONE', 'AG', '2', false);
        R += S.RunCell('Two V', 'NONE', 'F0', '1', false);
        R += S.RunCell('Two V', 'NONE', 'F1', '1', false);
        R += S.RunCell('Two V', 'NONE', 'LG', '1', false);
        R += S.RunCell('Two V', 'NONE', 'LG', '2', false);
        R += S.RunCell('Two V', 'NONE', 'L0', '1', false);
        R += S.RunCell('Two V', 'NONE', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'HIGH', 'AG', '1', false);
        R += S.RunCell('Two V', 'HIGH', 'AG', '2', false);
        R += S.RunCell('Two V', 'HIGH', 'F0', '1', false);
        R += S.RunCell('Two V', 'HIGH', 'F1', '1', false);
        R += S.RunCell('Two V', 'HIGH', 'LG', '1', false);
        R += S.RunCell('Two V', 'HIGH', 'LG', '2', false);
        R += S.RunCell('Two V', 'HIGH', 'L0', '1', false);
        R += S.RunCell('Two V', 'HIGH', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o1010~10 20 30;;AG2=10,A!1020,B#110,a!120,b!210,c!310,d!320,e~a10 a20 l110 l120 l210 l310 l320 o1020~10 20 30;;F01=1010,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o1010~10 20 30;;F11=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o1010~10 20 30;;LG1=10,A!20,B!30,C#1110,a~a10 a20 a30 l110 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!1120,b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10,A!20,B!30,C#1110,a~a10 a20 a30 l110 o30~10 20 30;;L11=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_ZERO()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'ZERO', 'AG', '1', false);
        R += S.RunCell('Two V', 'ZERO', 'AG', '2', false);
        R += S.RunCell('Two V', 'ZERO', 'F0', '1', false);
        R += S.RunCell('Two V', 'ZERO', 'F1', '1', false);
        R += S.RunCell('Two V', 'ZERO', 'LG', '1', false);
        R += S.RunCell('Two V', 'ZERO', 'LG', '2', false);
        R += S.RunCell('Two V', 'ZERO', 'L0', '1', false);
        R += S.RunCell('Two V', 'ZERO', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=0,A!10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!0,B!10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=0,A!10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A!10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#0,a!110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!0,b!110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#0,a!110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'TO10', 'AG', '1', false);
        R += S.RunCell('Two V', 'TO10', 'AG', '2', false);
        R += S.RunCell('Two V', 'TO10', 'F0', '1', false);
        R += S.RunCell('Two V', 'TO10', 'F1', '1', false);
        R += S.RunCell('Two V', 'TO10', 'LG', '1', false);
        R += S.RunCell('Two V', 'TO10', 'LG', '2', false);
        R += S.RunCell('Two V', 'TO10', 'L0', '1', false);
        R += S.RunCell('Two V', 'TO10', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!10,B!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!110,b!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'TO30', 'AG', '1', false);
        R += S.RunCell('Two V', 'TO30', 'AG', '2', false);
        R += S.RunCell('Two V', 'TO30', 'F0', '1', false);
        R += S.RunCell('Two V', 'TO30', 'F1', '1', false);
        R += S.RunCell('Two V', 'TO30', 'LG', '1', false);
        R += S.RunCell('Two V', 'TO30', 'LG', '2', false);
        R += S.RunCell('Two V', 'TO30', 'L0', '1', false);
        R += S.RunCell('Two V', 'TO30', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=30,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!30,B#110,a!120,b!210,c!310,d!320,e~a10 a20 l110 l120 l210 l310 l320 o30~10 20 30;;F01=30,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#320,a~a10 a20 a30 l110 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!320,b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10,A!20,B!30,C#320,a~a10 a20 a30 l110 o30~10 20 30;;L11=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'RENHIGH', 'AG', '1', false);
        R += S.RunCell('Two V', 'RENHIGH', 'AG', '2', false);
        R += S.RunCell('Two V', 'RENHIGH', 'F0', '1', false);
        R += S.RunCell('Two V', 'RENHIGH', 'F1', '1', false);
        R += S.RunCell('Two V', 'RENHIGH', 'LG', '1', false);
        R += S.RunCell('Two V', 'RENHIGH', 'LG', '2', false);
        R += S.RunCell('Two V', 'RENHIGH', 'L0', '1', false);
        R += S.RunCell('Two V', 'RENHIGH', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o1010~20 30 1010;;AG2=10,A!1020,B#110,a!120,b!210,c!310,d!320,e~a10 a20 l110 l120 l210 l310 l320 o1020~10 30 1020;;F01=1010,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o1010~20 30 1010;;F11=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o1010~20 30 1010;;LG1=10,A!20,B!30,C#1110,a~a10 a20 a30 l110 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!1120,b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10,A!20,B!30,C#1110,a~a10 a20 a30 l110 o30~10 20 30;;L11=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_RENMID()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'RENMID', 'AG', '1', false);
        R += S.RunCell('Two V', 'RENMID', 'AG', '2', false);
        R += S.RunCell('Two V', 'RENMID', 'F0', '1', false);
        R += S.RunCell('Two V', 'RENMID', 'F1', '1', false);
        R += S.RunCell('Two V', 'RENMID', 'LG', '1', false);
        R += S.RunCell('Two V', 'RENMID', 'LG', '2', false);
        R += S.RunCell('Two V', 'RENMID', 'L0', '1', false);
        R += S.RunCell('Two V', 'RENMID', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=25,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~20 25 30;;AG2=10,A!25,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 25 30;;F01=25,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~20 25 30;;F11=10,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~20 25 30;;LG1=10,A!20,B!30,C#115,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!115,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#115,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_RESET()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'RESET', 'AG', '1', false);
        R += S.RunCell('Two V', 'RESET', 'AG', '2', false);
        R += S.RunCell('Two V', 'RESET', 'F0', '1', false);
        R += S.RunCell('Two V', 'RESET', 'F1', '1', false);
        R += S.RunCell('Two V', 'RESET', 'LG', '1', false);
        R += S.RunCell('Two V', 'RESET', 'LG', '2', false);
        R += S.RunCell('Two V', 'RESET', 'L0', '1', false);
        R += S.RunCell('Two V', 'RESET', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'KEY', 'AG', '1', false);
        R += S.RunCell('Two V', 'KEY', 'AG', '2', false);
        R += S.RunCell('Two V', 'KEY', 'F0', '1', false);
        R += S.RunCell('Two V', 'KEY', 'F1', '1', false);
        R += S.RunCell('Two V', 'KEY', 'LG', '1', false);
        R += S.RunCell('Two V', 'KEY', 'LG', '2', false);
        R += S.RunCell('Two V', 'KEY', 'L0', '1', false);
        R += S.RunCell('Two V', 'KEY', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;AG2=10,A!20,B!30,C!10,A#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 a10 l110 l120 l210 l310 l320 o10~10 20 30;;F01=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;F11=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;LG1=10,A!20,B!30,C#110,a!310,d~a10 a20 a30 l110 l310 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!320,e!210,c!110,a!310,d~a10 a20 a30 l110 l120 l320 l210 l110 l310 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!310,d~a10 a20 a30 l110 l310 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!310,d~a10 a20 a30 l110 l310 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'DESC', 'AG', '1', false);
        R += S.RunCell('Two V', 'DESC', 'AG', '2', false);
        R += S.RunCell('Two V', 'DESC', 'F0', '1', false);
        R += S.RunCell('Two V', 'DESC', 'F1', '1', false);
        R += S.RunCell('Two V', 'DESC', 'LG', '1', false);
        R += S.RunCell('Two V', 'DESC', 'LG', '2', false);
        R += S.RunCell('Two V', 'DESC', 'L0', '1', false);
        R += S.RunCell('Two V', 'DESC', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;AG2=10,A!20,B!10,A#110,a!120,b!210,c!310,d!320,e~a10 a20 a10 l110 l120 l210 l310 l320 o10~10 20 30;;F01=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;F11=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;LG1=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!110,a~a10 a20 a30 l110 l120 l110 o30~10 20 30;;L01=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;L11=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_KEYDESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'KEYDESC', 'AG', '1', false);
        R += S.RunCell('Two V', 'KEYDESC', 'AG', '2', false);
        R += S.RunCell('Two V', 'KEYDESC', 'F0', '1', false);
        R += S.RunCell('Two V', 'KEYDESC', 'F1', '1', false);
        R += S.RunCell('Two V', 'KEYDESC', 'LG', '1', false);
        R += S.RunCell('Two V', 'KEYDESC', 'LG', '2', false);
        R += S.RunCell('Two V', 'KEYDESC', 'L0', '1', false);
        R += S.RunCell('Two V', 'KEYDESC', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!30,C!20,B#110,a!120,b!210,c!310,d!320,e~a10 a30 a20 l110 l120 l210 l310 l320 o20~10 20 30;;AG2=10,A!20,B#110,a!120,b!210,c!310,d!320,e~a10 a20 l110 l120 l210 l310 l320 o20~10 20 30;;F01=10,A!30,C!20,B#110,a!120,b!210,c!310,d!320,e~a10 a30 a20 l110 l120 l210 l310 l320 o20~10 20 30;;F11=10,A!30,C!20,B#110,a!120,b!210,c!310,d!320,e~a10 a30 a20 l110 l120 l210 l310 l320 o20~10 20 30;;LG1=10,A!20,B!30,C#110,a!310,d!210,c!120,b!320,e~a10 a20 a30 l110 l310 l210 l120 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!320,e~a10 a20 a30 l110 l120 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!310,d!210,c!120,b!320,e~a10 a20 a30 l110 l310 l210 l120 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!310,d!210,c!120,b!320,e~a10 a20 a30 l110 l310 l210 l120 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'FOWN', 'AG', '1', false);
        R += S.RunCell('Two V', 'FOWN', 'AG', '2', false);
        R += S.RunCell('Two V', 'FOWN', 'F0', '1', false);
        R += S.RunCell('Two V', 'FOWN', 'F1', '1', false);
        R += S.RunCell('Two V', 'FOWN', 'LG', '1', false);
        R += S.RunCell('Two V', 'FOWN', 'LG', '2', false);
        R += S.RunCell('Two V', 'FOWN', 'L0', '1', false);
        R += S.RunCell('Two V', 'FOWN', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;AG2=10,A!20,B#110,a!120,b!210,c!310,d!320,e~a10 a20 l110 l120 l210 l310 l320 o20~10 20 30;;F01=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;F11=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;LG1=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;L11=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_F30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'F30', 'AG', '1', false);
        R += S.RunCell('Two V', 'F30', 'AG', '2', false);
        R += S.RunCell('Two V', 'F30', 'F0', '1', false);
        R += S.RunCell('Two V', 'F30', 'F1', '1', false);
        R += S.RunCell('Two V', 'F30', 'LG', '1', false);
        R += S.RunCell('Two V', 'F30', 'LG', '2', false);
        R += S.RunCell('Two V', 'F30', 'L0', '1', false);
        R += S.RunCell('Two V', 'F30', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#110,a!320,e~a10 a20 a30 l110 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!320,e~a10 a20 a30 l110 l120 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!320,e~a10 a20 a30 l110 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!320,e~a10 a20 a30 l110 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_FNOT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'FNOT', 'AG', '1', false);
        R += S.RunCell('Two V', 'FNOT', 'AG', '2', false);
        R += S.RunCell('Two V', 'FNOT', 'F0', '1', false);
        R += S.RunCell('Two V', 'FNOT', 'F1', '1', false);
        R += S.RunCell('Two V', 'FNOT', 'LG', '1', false);
        R += S.RunCell('Two V', 'FNOT', 'LG', '2', false);
        R += S.RunCell('Two V', 'FNOT', 'L0', '1', false);
        R += S.RunCell('Two V', 'FNOT', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#110,a!210,c!310,d!320,e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!210,c!310,d!320,e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!210,c!310,d!320,e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'FALL', 'AG', '1', false);
        R += S.RunCell('Two V', 'FALL', 'AG', '2', false);
        R += S.RunCell('Two V', 'FALL', 'F0', '1', false);
        R += S.RunCell('Two V', 'FALL', 'F1', '1', false);
        R += S.RunCell('Two V', 'FALL', 'LG', '1', false);
        R += S.RunCell('Two V', 'FALL', 'LG', '2', false);
        R += S.RunCell('Two V', 'FALL', 'L0', '1', false);
        R += S.RunCell('Two V', 'FALL', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'MARK', 'AG', '1', false);
        R += S.RunCell('Two V', 'MARK', 'AG', '2', false);
        R += S.RunCell('Two V', 'MARK', 'F0', '1', false);
        R += S.RunCell('Two V', 'MARK', 'F1', '1', false);
        R += S.RunCell('Two V', 'MARK', 'LG', '1', false);
        R += S.RunCell('Two V', 'MARK', 'LG', '2', false);
        R += S.RunCell('Two V', 'MARK', 'L0', '1', false);
        R += S.RunCell('Two V', 'MARK', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;AG2=10,A!20,B#110,a!120,b!210,c!310,d!320,e~a10 a20 l110 l120 l210 l310 l320 o20~10 20 30;;F01=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;F11=10,A#110,a!120,b!210,c!310,d!320,e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;LG1=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;L11=10,A!20,B!30,C#110,a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_NEXT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'NEXT', 'AG', '1', false);
        R += S.RunCell('Two V', 'NEXT', 'AG', '2', false);
        R += S.RunCell('Two V', 'NEXT', 'F0', '1', false);
        R += S.RunCell('Two V', 'NEXT', 'F1', '1', false);
        R += S.RunCell('Two V', 'NEXT', 'LG', '1', false);
        R += S.RunCell('Two V', 'NEXT', 'LG', '2', false);
        R += S.RunCell('Two V', 'NEXT', 'L0', '1', false);
        R += S.RunCell('Two V', 'NEXT', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 l110 l120 l210 l310 l320 o30~10 20 30;;F01=20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#120,b!210,c!310,d!320,e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!210,c!310,d!320,e~a10 a20 a30 l110 l120 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#120,b!210,c!310,d!320,e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,b!210,c!310,d!320,e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_COMPANY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'COMPANY', 'AG', '1', false);
        R += S.RunCell('Two V', 'COMPANY', 'AG', '2', false);
        R += S.RunCell('Two V', 'COMPANY', 'F0', '1', false);
        R += S.RunCell('Two V', 'COMPANY', 'F1', '1', false);
        R += S.RunCell('Two V', 'COMPANY', 'LG', '1', false);
        R += S.RunCell('Two V', 'COMPANY', 'LG', '2', false);
        R += S.RunCell('Two V', 'COMPANY', 'L0', '1', false);
        R += S.RunCell('Two V', 'COMPANY', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTwo_DELOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two V', 'DELOWN', 'AG', '1', false);
        R += S.RunCell('Two V', 'DELOWN', 'AG', '2', false);
        R += S.RunCell('Two V', 'DELOWN', 'F0', '1', false);
        R += S.RunCell('Two V', 'DELOWN', 'F1', '1', false);
        R += S.RunCell('Two V', 'DELOWN', 'LG', '1', false);
        R += S.RunCell('Two V', 'DELOWN', 'LG', '2', false);
        R += S.RunCell('Two V', 'DELOWN', 'L0', '1', false);
        R += S.RunCell('Two V', 'DELOWN', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~20 30;;AG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 30;;F01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~20 30;;F11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~20 30;;LG1=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10,A!20,B!30,C#110,a!120,b!210,c!310,d!320,e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_NONE()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'NONE', 'AG', '1', false);
        R += S.RunCell('Nested V', 'NONE', 'AG', '2', false);
        R += S.RunCell('Nested V', 'NONE', 'F0', '1', false);
        R += S.RunCell('Nested V', 'NONE', 'F1', '1', false);
        R += S.RunCell('Nested V', 'NONE', 'LG', '1', false);
        R += S.RunCell('Nested V', 'NONE', 'LG', '2', false);
        R += S.RunCell('Nested V', 'NONE', 'L0', '1', false);
        R += S.RunCell('Nested V', 'NONE', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'HIGH', 'AG', '1', false);
        R += S.RunCell('Nested V', 'HIGH', 'AG', '2', false);
        R += S.RunCell('Nested V', 'HIGH', 'F0', '1', false);
        R += S.RunCell('Nested V', 'HIGH', 'F1', '1', false);
        R += S.RunCell('Nested V', 'HIGH', 'LG', '1', false);
        R += S.RunCell('Nested V', 'HIGH', 'LG', '2', false);
        R += S.RunCell('Nested V', 'HIGH', 'L0', '1', false);
        R += S.RunCell('Nested V', 'HIGH', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010,A,#~a10 o1010~10 20 30;;AG2=10,A,110,a!120,b#!1020,B,#~a10 l110 l120 a20 o1020~10 20 30;;F01=1010,A,#~a10 o1010~10 20 30;;F11=10,A,#~a10 o1010~10 20 30;;LG1=10,A,1110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!1120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,1110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_ZERO()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'ZERO', 'AG', '1', false);
        R += S.RunCell('Nested V', 'ZERO', 'AG', '2', false);
        R += S.RunCell('Nested V', 'ZERO', 'F0', '1', false);
        R += S.RunCell('Nested V', 'ZERO', 'F1', '1', false);
        R += S.RunCell('Nested V', 'ZERO', 'LG', '1', false);
        R += S.RunCell('Nested V', 'ZERO', 'LG', '2', false);
        R += S.RunCell('Nested V', 'ZERO', 'L0', '1', false);
        R += S.RunCell('Nested V', 'ZERO', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=0,A,#!10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!0,B,#!10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=0,A,#!10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10,A,#!10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10,A,0,a!110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!0,b!110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,0,a!110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'TO10', 'AG', '1', false);
        R += S.RunCell('Nested V', 'TO10', 'AG', '2', false);
        R += S.RunCell('Nested V', 'TO10', 'F0', '1', false);
        R += S.RunCell('Nested V', 'TO10', 'F1', '1', false);
        R += S.RunCell('Nested V', 'TO10', 'LG', '1', false);
        R += S.RunCell('Nested V', 'TO10', 'LG', '2', false);
        R += S.RunCell('Nested V', 'TO10', 'L0', '1', false);
        R += S.RunCell('Nested V', 'TO10', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!10,B,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!110,b!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'TO30', 'AG', '1', false);
        R += S.RunCell('Nested V', 'TO30', 'AG', '2', false);
        R += S.RunCell('Nested V', 'TO30', 'F0', '1', false);
        R += S.RunCell('Nested V', 'TO30', 'F1', '1', false);
        R += S.RunCell('Nested V', 'TO30', 'LG', '1', false);
        R += S.RunCell('Nested V', 'TO30', 'LG', '2', false);
        R += S.RunCell('Nested V', 'TO30', 'L0', '1', false);
        R += S.RunCell('Nested V', 'TO30', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=30,A,310,d!320,e#~a10 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!30,B,310,d!320,e#~a10 l110 l120 a20 l310 l320 o30~10 20 30;;F01=30,A,310,d!320,e#~a10 l310 l320 o30~10 20 30;;F11=10,A,310,d!320,e#~a10 l310 l320 o30~10 20 30;;LG1=10,A,320,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!320,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,320,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'RENHIGH', 'AG', '1', false);
        R += S.RunCell('Nested V', 'RENHIGH', 'AG', '2', false);
        R += S.RunCell('Nested V', 'RENHIGH', 'F0', '1', false);
        R += S.RunCell('Nested V', 'RENHIGH', 'F1', '1', false);
        R += S.RunCell('Nested V', 'RENHIGH', 'LG', '1', false);
        R += S.RunCell('Nested V', 'RENHIGH', 'LG', '2', false);
        R += S.RunCell('Nested V', 'RENHIGH', 'L0', '1', false);
        R += S.RunCell('Nested V', 'RENHIGH', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010,A,#~a10 o1010~20 30 1010;;AG2=10,A,110,a!120,b#!1020,B,#~a10 l110 l120 a20 o1020~10 30 1020;;F01=1010,A,#~a10 o1010~20 30 1010;;F11=10,A,#~a10 o1010~20 30 1010;;LG1=10,A,1110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!1120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,1110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_RENMID()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'RENMID', 'AG', '1', false);
        R += S.RunCell('Nested V', 'RENMID', 'AG', '2', false);
        R += S.RunCell('Nested V', 'RENMID', 'F0', '1', false);
        R += S.RunCell('Nested V', 'RENMID', 'F1', '1', false);
        R += S.RunCell('Nested V', 'RENMID', 'LG', '1', false);
        R += S.RunCell('Nested V', 'RENMID', 'LG', '2', false);
        R += S.RunCell('Nested V', 'RENMID', 'L0', '1', false);
        R += S.RunCell('Nested V', 'RENMID', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=25,A,#!30,C,310,d!320,e#~a10 a30 l310 l320 o30~20 25 30;;AG2=10,A,110,a!120,b#!25,B,#!30,C,310,d!320,e#~a10 l110 l120 a20 a30 l310 l320 o30~10 25 30;;F01=25,A,#!30,C,310,d!320,e#~a10 a30 l310 l320 o30~20 25 30;;F11=10,A,#!30,C,310,d!320,e#~a10 a30 l310 l320 o30~20 25 30;;LG1=10,A,115,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!115,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,115,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_RESET()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'RESET', 'AG', '1', false);
        R += S.RunCell('Nested V', 'RESET', 'AG', '2', false);
        R += S.RunCell('Nested V', 'RESET', 'F0', '1', false);
        R += S.RunCell('Nested V', 'RESET', 'F1', '1', false);
        R += S.RunCell('Nested V', 'RESET', 'LG', '1', false);
        R += S.RunCell('Nested V', 'RESET', 'LG', '2', false);
        R += S.RunCell('Nested V', 'RESET', 'L0', '1', false);
        R += S.RunCell('Nested V', 'RESET', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10,A,110,a!120,b!210,c!310,d!320,e#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 l210 l310 l320 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b!210,c!310,d!320,e#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 l210 l310 l320 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a!120,b!210,c!310,d!320,e#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 l210 l310 l320 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!120,b!210,c!310,d!320,e#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 l210 l310 l320 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'KEY', 'AG', '1', false);
        R += S.RunCell('Nested V', 'KEY', 'AG', '2', false);
        R += S.RunCell('Nested V', 'KEY', 'F0', '1', false);
        R += S.RunCell('Nested V', 'KEY', 'F1', '1', false);
        R += S.RunCell('Nested V', 'KEY', 'LG', '1', false);
        R += S.RunCell('Nested V', 'KEY', 'LG', '2', false);
        R += S.RunCell('Nested V', 'KEY', 'L0', '1', false);
        R += S.RunCell('Nested V', 'KEY', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#!10,A,110,a!120,b#~a10 l110 l120 a20 l210 a30 l310 l320 a10 l110 l120 o10~10 20 30;;F01=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;F11=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;LG1=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b!110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'DESC', 'AG', '1', false);
        R += S.RunCell('Nested V', 'DESC', 'AG', '2', false);
        R += S.RunCell('Nested V', 'DESC', 'F0', '1', false);
        R += S.RunCell('Nested V', 'DESC', 'F1', '1', false);
        R += S.RunCell('Nested V', 'DESC', 'LG', '1', false);
        R += S.RunCell('Nested V', 'DESC', 'LG', '2', false);
        R += S.RunCell('Nested V', 'DESC', 'L0', '1', false);
        R += S.RunCell('Nested V', 'DESC', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!10,A,110,a!120,b#~a10 l110 l120 a20 l210 a10 l110 l120 o10~10 20 30;;F01=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;F11=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;LG1=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b!110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_KEYDESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'KEYDESC', 'AG', '1', false);
        R += S.RunCell('Nested V', 'KEYDESC', 'AG', '2', false);
        R += S.RunCell('Nested V', 'KEYDESC', 'F0', '1', false);
        R += S.RunCell('Nested V', 'KEYDESC', 'F1', '1', false);
        R += S.RunCell('Nested V', 'KEYDESC', 'LG', '1', false);
        R += S.RunCell('Nested V', 'KEYDESC', 'LG', '2', false);
        R += S.RunCell('Nested V', 'KEYDESC', 'L0', '1', false);
        R += S.RunCell('Nested V', 'KEYDESC', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!30,C,310,d!320,e#!20,B,210,c#~a10 l110 l120 a30 l310 l320 a20 l210 o20~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#~a10 l110 l120 a20 l210 o20~10 20 30;;F01=10,A,110,a!120,b#!30,C,310,d!320,e#!20,B,210,c#~a10 l110 l120 a30 l310 l320 a20 l210 o20~10 20 30;;F11=10,A,110,a!120,b#!30,C,310,d!320,e#!20,B,210,c#~a10 l110 l120 a30 l310 l320 a20 l210 o20~10 20 30;;LG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'FOWN', 'AG', '1', false);
        R += S.RunCell('Nested V', 'FOWN', 'AG', '2', false);
        R += S.RunCell('Nested V', 'FOWN', 'F0', '1', false);
        R += S.RunCell('Nested V', 'FOWN', 'F1', '1', false);
        R += S.RunCell('Nested V', 'FOWN', 'LG', '1', false);
        R += S.RunCell('Nested V', 'FOWN', 'LG', '2', false);
        R += S.RunCell('Nested V', 'FOWN', 'L0', '1', false);
        R += S.RunCell('Nested V', 'FOWN', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#~a10 l110 l120 a20 l210 o20~10 20 30;;F01=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;F11=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;LG1=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_F30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'F30', 'AG', '1', false);
        R += S.RunCell('Nested V', 'F30', 'AG', '2', false);
        R += S.RunCell('Nested V', 'F30', 'F0', '1', false);
        R += S.RunCell('Nested V', 'F30', 'F1', '1', false);
        R += S.RunCell('Nested V', 'F30', 'LG', '1', false);
        R += S.RunCell('Nested V', 'F30', 'LG', '2', false);
        R += S.RunCell('Nested V', 'F30', 'L0', '1', false);
        R += S.RunCell('Nested V', 'F30', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!30,C,310,d!320,e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10,A,110,a!120,b#!30,C,310,d!320,e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;F11=10,A,110,a!120,b#!30,C,310,d!320,e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;LG1=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_FNOT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'FNOT', 'AG', '1', false);
        R += S.RunCell('Nested V', 'FNOT', 'AG', '2', false);
        R += S.RunCell('Nested V', 'FNOT', 'F0', '1', false);
        R += S.RunCell('Nested V', 'FNOT', 'F1', '1', false);
        R += S.RunCell('Nested V', 'FNOT', 'LG', '1', false);
        R += S.RunCell('Nested V', 'FNOT', 'LG', '2', false);
        R += S.RunCell('Nested V', 'FNOT', 'L0', '1', false);
        R += S.RunCell('Nested V', 'FNOT', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!30,C,310,d!320,e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10,A,110,a!120,b#!30,C,310,d!320,e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;F11=10,A,110,a!120,b#!30,C,310,d!320,e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;LG1=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'FALL', 'AG', '1', false);
        R += S.RunCell('Nested V', 'FALL', 'AG', '2', false);
        R += S.RunCell('Nested V', 'FALL', 'F0', '1', false);
        R += S.RunCell('Nested V', 'FALL', 'F1', '1', false);
        R += S.RunCell('Nested V', 'FALL', 'LG', '1', false);
        R += S.RunCell('Nested V', 'FALL', 'LG', '2', false);
        R += S.RunCell('Nested V', 'FALL', 'L0', '1', false);
        R += S.RunCell('Nested V', 'FALL', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'MARK', 'AG', '1', false);
        R += S.RunCell('Nested V', 'MARK', 'AG', '2', false);
        R += S.RunCell('Nested V', 'MARK', 'F0', '1', false);
        R += S.RunCell('Nested V', 'MARK', 'F1', '1', false);
        R += S.RunCell('Nested V', 'MARK', 'LG', '1', false);
        R += S.RunCell('Nested V', 'MARK', 'LG', '2', false);
        R += S.RunCell('Nested V', 'MARK', 'L0', '1', false);
        R += S.RunCell('Nested V', 'MARK', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#~a10 l110 l120 a20 l210 o20~10 20 30;;F01=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;F11=10,A,110,a!120,b#~a10 l110 l120 o10~10 20 30;;LG1=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_NEXT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'NEXT', 'AG', '1', false);
        R += S.RunCell('Nested V', 'NEXT', 'AG', '2', false);
        R += S.RunCell('Nested V', 'NEXT', 'F0', '1', false);
        R += S.RunCell('Nested V', 'NEXT', 'F1', '1', false);
        R += S.RunCell('Nested V', 'NEXT', 'LG', '1', false);
        R += S.RunCell('Nested V', 'NEXT', 'LG', '2', false);
        R += S.RunCell('Nested V', 'NEXT', 'L0', '1', false);
        R += S.RunCell('Nested V', 'NEXT', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=20,B,210,c#!30,C,310,d!320,e#~a10 l210 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!30,C,310,d!320,e#~a10 l110 l120 a20 l310 l320 o30~10 20 30;;F01=20,B,210,c#!30,C,310,d!320,e#~a10 l210 a30 l310 l320 o30~10 20 30;;F11=10,B,210,c#!30,C,310,d!320,e#~a10 l210 a30 l310 l320 o30~10 20 30;;LG1=10,A,120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_COMPANY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'COMPANY', 'AG', '1', false);
        R += S.RunCell('Nested V', 'COMPANY', 'AG', '2', false);
        R += S.RunCell('Nested V', 'COMPANY', 'F0', '1', false);
        R += S.RunCell('Nested V', 'COMPANY', 'F1', '1', false);
        R += S.RunCell('Nested V', 'COMPANY', 'LG', '1', false);
        R += S.RunCell('Nested V', 'COMPANY', 'LG', '2', false);
        R += S.RunCell('Nested V', 'COMPANY', 'L0', '1', false);
        R += S.RunCell('Nested V', 'COMPANY', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure VariableNested_DELOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested V', 'DELOWN', 'AG', '1', false);
        R += S.RunCell('Nested V', 'DELOWN', 'AG', '2', false);
        R += S.RunCell('Nested V', 'DELOWN', 'F0', '1', false);
        R += S.RunCell('Nested V', 'DELOWN', 'F1', '1', false);
        R += S.RunCell('Nested V', 'DELOWN', 'LG', '1', false);
        R += S.RunCell('Nested V', 'DELOWN', 'LG', '2', false);
        R += S.RunCell('Nested V', 'DELOWN', 'L0', '1', false);
        R += S.RunCell('Nested V', 'DELOWN', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~20 30;;AG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 30;;F01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~20 30;;F11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~20 30;;LG1=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10,A,110,a!120,b#!20,B,210,c#!30,C,310,d!320,e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_NONE()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'NONE', 'AG', 'E', false);
        R += S.RunCell('One F', 'NONE', 'AG', 'E', true);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGE=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AGE=10  A!20  B~a10 a20 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'HIGH', 'AG', '1', false);
        R += S.RunCell('One F', 'HIGH', 'AG', '2', false);
        R += S.RunCell('One F', 'HIGH', 'AG', 'E', false);
        R += S.RunCell('One F', 'HIGH', 'F0', '1', false);
        R += S.RunCell('One F', 'HIGH', 'F0', '2', false);
        R += S.RunCell('One F', 'HIGH', 'F0', 'E', false);
        R += S.RunCell('One F', 'HIGH', 'F1', '1', false);
        R += S.RunCell('One F', 'HIGH', 'F1', '2', false);
        R += S.RunCell('One F', 'HIGH', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010A~a10 o1010~10 20 30;;AG2=10  A!1020B~a10 a20 o1020~10 20 30;;AGE=1010A~a10 o1010~10 20 30;;F01=1010A~a10 o1010~10 20 30;;F02=10  A!1020B~a10 a20 o1020~10 20 30;;F0E=1010A~a10 o1010~10 20 30;;F11=10  A~a10 o1010~10 20 30;;F12=10  A!20  B~a10 a20 o1020~10 20 30;;F1E=10  A~a10 o1010~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_ZERO()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'ZERO', 'AG', '1', false);
        R += S.RunCell('One F', 'ZERO', 'AG', '2', false);
        R += S.RunCell('One F', 'ZERO', 'AG', 'E', false);
        R += S.RunCell('One F', 'ZERO', 'F0', '1', false);
        R += S.RunCell('One F', 'ZERO', 'F0', '2', false);
        R += S.RunCell('One F', 'ZERO', 'F0', 'E', false);
        R += S.RunCell('One F', 'ZERO', 'F1', '1', false);
        R += S.RunCell('One F', 'ZERO', 'F1', '2', false);
        R += S.RunCell('One F', 'ZERO', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=0   A!10  A!20  B!30  C~a10 a10 a20 a30 o30~10 20 30;;AG2=10  A!0   B!10  A!20  B!30  C~a10 a20 a10 a20 a30 o30~10 20 30;;AGE=0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A~a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 o10~10 20 30;;F01=0   A!10  A!20  B!30  C~a10 a10 a20 a30 o30~10 20 30;;F02=10  A!0   B!10  A!20  B!30  C~a10 a20 a10 a20 a30 o30~10 20 30;;F0E=0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A!0   A~a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 o10~10 20 30;;F11=10  A!10  A!20  B!30  C~a10 a10 a20 a30 o30~10 20 30;;F12=10  A!20  B!10  A!20  B!30  C~a10 a20 a10 a20 a30 o30~10 20 30;;F1E=10  A!10  A!10  A!10  A!10  A!10  A!10  A!10  A!10  A!10  A!10  A!10  A~a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'TO10', 'AG', '1', false);
        R += S.RunCell('One F', 'TO10', 'AG', '2', false);
        R += S.RunCell('One F', 'TO10', 'AG', 'E', false);
        R += S.RunCell('One F', 'TO10', 'F0', '1', false);
        R += S.RunCell('One F', 'TO10', 'F0', '2', false);
        R += S.RunCell('One F', 'TO10', 'F0', 'E', false);
        R += S.RunCell('One F', 'TO10', 'F1', '1', false);
        R += S.RunCell('One F', 'TO10', 'F1', '2', false);
        R += S.RunCell('One F', 'TO10', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AG2=10  A!10  B!20  B!30  C~a10 a20 a20 a30 o30~10 20 30;;AGE=10  A!10  B!10  B!10  B!10  B!10  B!10  B!10  B!10  B!10  B!10  B!10  B~a10 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 o20~10 20 30;;F01=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F02=10  A!10  B!20  B!30  C~a10 a20 a20 a30 o30~10 20 30;;F0E=10  A!10  B!10  B!10  B!10  B!10  B!10  B!10  B!10  B!10  B!10  B!10  B~a10 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 o20~10 20 30;;F11=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F12=10  A!20  B!20  B!30  C~a10 a20 a20 a30 o30~10 20 30;;F1E=10  A!20  B!20  B!20  B!20  B!20  B!20  B!20  B!20  B!20  B!20  B!20  B~a10 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 a20 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'TO30', 'AG', '1', false);
        R += S.RunCell('One F', 'TO30', 'AG', '2', false);
        R += S.RunCell('One F', 'TO30', 'AG', 'E', false);
        R += S.RunCell('One F', 'TO30', 'F0', '1', false);
        R += S.RunCell('One F', 'TO30', 'F0', '2', false);
        R += S.RunCell('One F', 'TO30', 'F0', 'E', false);
        R += S.RunCell('One F', 'TO30', 'F1', '1', false);
        R += S.RunCell('One F', 'TO30', 'F1', '2', false);
        R += S.RunCell('One F', 'TO30', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=30  A~a10 o30~10 20 30;;AG2=10  A!30  B~a10 a20 o30~10 20 30;;AGE=30  A~a10 o30~10 20 30;;F01=30  A~a10 o30~10 20 30;;F02=10  A!30  B~a10 a20 o30~10 20 30;;F0E=30  A~a10 o30~10 20 30;;F11=10  A~a10 o30~10 20 30;;F12=10  A!20  B~a10 a20 o30~10 20 30;;F1E=10  A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'RENHIGH', 'AG', '1', false);
        R += S.RunCell('One F', 'RENHIGH', 'AG', '2', false);
        R += S.RunCell('One F', 'RENHIGH', 'AG', 'E', false);
        R += S.RunCell('One F', 'RENHIGH', 'F0', '1', false);
        R += S.RunCell('One F', 'RENHIGH', 'F0', '2', false);
        R += S.RunCell('One F', 'RENHIGH', 'F0', 'E', false);
        R += S.RunCell('One F', 'RENHIGH', 'F1', '1', false);
        R += S.RunCell('One F', 'RENHIGH', 'F1', '2', false);
        R += S.RunCell('One F', 'RENHIGH', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010A~a10 o1010~20 30 1010;;AG2=10  A!1020B~a10 a20 o1020~10 30 1020;;AGE=1010A~a10 o1010~20 30 1010;;F01=1010A~a10 o1010~20 30 1010;;F02=10  A!1020B~a10 a20 o1020~10 30 1020;;F0E=1010A~a10 o1010~20 30 1010;;F11=10  A~a10 o1010~20 30 1010;;F12=10  A!20  B~a10 a20 o1020~10 30 1020;;F1E=10  A~a10 o1010~20 30 1010;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_RENMID()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'RENMID', 'AG', '1', false);
        R += S.RunCell('One F', 'RENMID', 'AG', '2', false);
        R += S.RunCell('One F', 'RENMID', 'AG', 'E', false);
        R += S.RunCell('One F', 'RENMID', 'F0', '1', false);
        R += S.RunCell('One F', 'RENMID', 'F0', '2', false);
        R += S.RunCell('One F', 'RENMID', 'F0', 'E', false);
        R += S.RunCell('One F', 'RENMID', 'F1', '1', false);
        R += S.RunCell('One F', 'RENMID', 'F1', '2', false);
        R += S.RunCell('One F', 'RENMID', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=25  A!30  C~a10 a30 o30~20 25 30;;AG2=10  A!25  B!30  C~a10 a20 a30 o30~10 25 30;;AGE=ERR The record in table XTF Row already exists. Identification fields and values: Id=''25''~a10 a30 ~10 20 30;;F01=25  A!30  C~a10 a30 o30~20 25 30;;F02=10  A!25  B!30  C~a10 a20 a30 o30~10 25 30;;F0E=ERR The record in table XTF Row already exists. Identification fields and values: Id=''25''~a10 a30 ~10 20 30;;F11=10  A!30  C~a10 a30 o30~20 25 30;;F12=10  A!20  B!30  C~a10 a20 a30 o30~10 25 30;;F1E=ERR The record in table XTF Row already exists. Identification fields and values: Id=''25''~a10 a30 ~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_RESET()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'RESET', 'AG', '1', false);
        R += S.RunCell('One F', 'RESET', 'AG', '2', false);
        R += S.RunCell('One F', 'RESET', 'AG', 'E', false);
        R += S.RunCell('One F', 'RESET', 'F0', '1', false);
        R += S.RunCell('One F', 'RESET', 'F0', '2', false);
        R += S.RunCell('One F', 'RESET', 'F0', 'E', false);
        R += S.RunCell('One F', 'RESET', 'F1', '1', false);
        R += S.RunCell('One F', 'RESET', 'F1', '2', false);
        R += S.RunCell('One F', 'RESET', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AG2=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AGE=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F01=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F02=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F0E=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F11=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F12=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F1E=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'KEY', 'AG', '1', false);
        R += S.RunCell('One F', 'KEY', 'AG', '2', false);
        R += S.RunCell('One F', 'KEY', 'AG', 'E', false);
        R += S.RunCell('One F', 'KEY', 'F0', '1', false);
        R += S.RunCell('One F', 'KEY', 'F0', '2', false);
        R += S.RunCell('One F', 'KEY', 'F0', 'E', false);
        R += S.RunCell('One F', 'KEY', 'F1', '1', false);
        R += S.RunCell('One F', 'KEY', 'F1', '2', false);
        R += S.RunCell('One F', 'KEY', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o10~10 20 30;;AG2=10  A!20  B!30  C!10  A~a10 a20 a30 a10 o10~10 20 30;;AGE=10  A~a10 o10~10 20 30;;F01=10  A~a10 o10~10 20 30;;F02=10  A!20  B!30  C!10  A~a10 a20 a30 a10 o10~10 20 30;;F0E=10  A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;F12=10  A!20  B!30  C!10  A~a10 a20 a30 a10 o10~10 20 30;;F1E=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DESC', 'AG', '1', false);
        R += S.RunCell('One F', 'DESC', 'AG', '2', false);
        R += S.RunCell('One F', 'DESC', 'AG', 'E', false);
        R += S.RunCell('One F', 'DESC', 'F0', '1', false);
        R += S.RunCell('One F', 'DESC', 'F0', '2', false);
        R += S.RunCell('One F', 'DESC', 'F0', 'E', false);
        R += S.RunCell('One F', 'DESC', 'F1', '1', false);
        R += S.RunCell('One F', 'DESC', 'F1', '2', false);
        R += S.RunCell('One F', 'DESC', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o10~10 20 30;;AG2=10  A!20  B!10  A~a10 a20 a10 o10~10 20 30;;AGE=10  A~a10 o10~10 20 30;;F01=10  A~a10 o10~10 20 30;;F02=10  A!20  B!10  A~a10 a20 a10 o10~10 20 30;;F0E=10  A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;F12=10  A!20  B!10  A~a10 a20 a10 o10~10 20 30;;F1E=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_KEYDESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'KEYDESC', 'AG', '1', false);
        R += S.RunCell('One F', 'KEYDESC', 'AG', '2', false);
        R += S.RunCell('One F', 'KEYDESC', 'AG', 'E', false);
        R += S.RunCell('One F', 'KEYDESC', 'F0', '1', false);
        R += S.RunCell('One F', 'KEYDESC', 'F0', '2', false);
        R += S.RunCell('One F', 'KEYDESC', 'F0', 'E', false);
        R += S.RunCell('One F', 'KEYDESC', 'F1', '1', false);
        R += S.RunCell('One F', 'KEYDESC', 'F1', '2', false);
        R += S.RunCell('One F', 'KEYDESC', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!30  C!20  B~a10 a30 a20 o20~10 20 30;;AG2=10  A!20  B~a10 a20 o20~10 20 30;;AGE=10  A!30  C!20  B~a10 a30 a20 o20~10 20 30;;F01=10  A!30  C!20  B~a10 a30 a20 o20~10 20 30;;F02=10  A!20  B~a10 a20 o20~10 20 30;;F0E=10  A!30  C!20  B~a10 a30 a20 o20~10 20 30;;F11=10  A!30  C!20  B~a10 a30 a20 o20~10 20 30;;F12=10  A!20  B~a10 a20 o20~10 20 30;;F1E=10  A!30  C!20  B~a10 a30 a20 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'FOWN', 'AG', '1', false);
        R += S.RunCell('One F', 'FOWN', 'AG', '2', false);
        R += S.RunCell('One F', 'FOWN', 'AG', 'E', false);
        R += S.RunCell('One F', 'FOWN', 'F0', '1', false);
        R += S.RunCell('One F', 'FOWN', 'F0', '2', false);
        R += S.RunCell('One F', 'FOWN', 'F0', 'E', false);
        R += S.RunCell('One F', 'FOWN', 'F1', '1', false);
        R += S.RunCell('One F', 'FOWN', 'F1', '2', false);
        R += S.RunCell('One F', 'FOWN', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o10~10 20 30;;AG2=10  A!20  B~a10 a20 o20~10 20 30;;AGE=10  A~a10 o10~10 20 30;;F01=10  A~a10 o10~10 20 30;;F02=10  A!20  B~a10 a20 o20~10 20 30;;F0E=10  A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;F12=10  A!20  B~a10 a20 o20~10 20 30;;F1E=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_F30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'F30', 'AG', '1', false);
        R += S.RunCell('One F', 'F30', 'AG', '2', false);
        R += S.RunCell('One F', 'F30', 'AG', 'E', false);
        R += S.RunCell('One F', 'F30', 'F0', '1', false);
        R += S.RunCell('One F', 'F30', 'F0', '2', false);
        R += S.RunCell('One F', 'F30', 'F0', 'E', false);
        R += S.RunCell('One F', 'F30', 'F1', '1', false);
        R += S.RunCell('One F', 'F30', 'F1', '2', false);
        R += S.RunCell('One F', 'F30', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!30  C~a10 a30 o30~10 20 30;;AG2=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AGE=10  A!30  C~a10 a30 o30~10 20 30;;F01=10  A!30  C~a10 a30 o30~10 20 30;;F02=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F0E=10  A!30  C~a10 a30 o30~10 20 30;;F11=10  A!30  C~a10 a30 o30~10 20 30;;F12=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F1E=10  A!30  C~a10 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_FNOT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'FNOT', 'AG', '1', false);
        R += S.RunCell('One F', 'FNOT', 'AG', '2', false);
        R += S.RunCell('One F', 'FNOT', 'AG', 'E', false);
        R += S.RunCell('One F', 'FNOT', 'F0', '1', false);
        R += S.RunCell('One F', 'FNOT', 'F0', '2', false);
        R += S.RunCell('One F', 'FNOT', 'F0', 'E', false);
        R += S.RunCell('One F', 'FNOT', 'F1', '1', false);
        R += S.RunCell('One F', 'FNOT', 'F1', '2', false);
        R += S.RunCell('One F', 'FNOT', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!30  C~a10 a30 o30~10 20 30;;AG2=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AGE=10  A!30  C~a10 a30 o30~10 20 30;;F01=10  A!30  C~a10 a30 o30~10 20 30;;F02=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F0E=10  A!30  C~a10 a30 o30~10 20 30;;F11=10  A!30  C~a10 a30 o30~10 20 30;;F12=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F1E=10  A!30  C~a10 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'FALL', 'AG', '1', false);
        R += S.RunCell('One F', 'FALL', 'AG', '2', false);
        R += S.RunCell('One F', 'FALL', 'AG', 'E', false);
        R += S.RunCell('One F', 'FALL', 'F0', '1', false);
        R += S.RunCell('One F', 'FALL', 'F0', '2', false);
        R += S.RunCell('One F', 'FALL', 'F0', 'E', false);
        R += S.RunCell('One F', 'FALL', 'F1', '1', false);
        R += S.RunCell('One F', 'FALL', 'F1', '2', false);
        R += S.RunCell('One F', 'FALL', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AG2=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AGE=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F01=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F02=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F0E=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F11=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F12=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F1E=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'MARK', 'AG', '1', false);
        R += S.RunCell('One F', 'MARK', 'AG', '2', false);
        R += S.RunCell('One F', 'MARK', 'AG', 'E', false);
        R += S.RunCell('One F', 'MARK', 'F0', '1', false);
        R += S.RunCell('One F', 'MARK', 'F0', '2', false);
        R += S.RunCell('One F', 'MARK', 'F0', 'E', false);
        R += S.RunCell('One F', 'MARK', 'F1', '1', false);
        R += S.RunCell('One F', 'MARK', 'F1', '2', false);
        R += S.RunCell('One F', 'MARK', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o10~10 20 30;;AG2=10  A!20  B~a10 a20 o20~10 20 30;;AGE=10  A~a10 o10~10 20 30;;F01=10  A~a10 o10~10 20 30;;F02=10  A!20  B~a10 a20 o20~10 20 30;;F0E=10  A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;F12=10  A!20  B~a10 a20 o20~10 20 30;;F1E=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_NEXT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'NEXT', 'AG', '1', false);
        R += S.RunCell('One F', 'NEXT', 'AG', '2', false);
        R += S.RunCell('One F', 'NEXT', 'AG', 'E', false);
        R += S.RunCell('One F', 'NEXT', 'F0', '1', false);
        R += S.RunCell('One F', 'NEXT', 'F0', '2', false);
        R += S.RunCell('One F', 'NEXT', 'F0', 'E', false);
        R += S.RunCell('One F', 'NEXT', 'F1', '1', false);
        R += S.RunCell('One F', 'NEXT', 'F1', '2', false);
        R += S.RunCell('One F', 'NEXT', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=20  B!30  C~a10 a30 o30~10 20 30;;AG2=10  A!30  C~a10 a20 o30~10 20 30;;AGE=20  B!30  C~a10 a30 o30~10 20 30;;F01=20  B!30  C~a10 a30 o30~10 20 30;;F02=10  A!30  C~a10 a20 o30~10 20 30;;F0E=20  B!30  C~a10 a30 o30~10 20 30;;F11=10  B!30  C~a10 a30 o30~10 20 30;;F12=10  A!20  C~a10 a20 o30~10 20 30;;F1E=10  B!30  C~a10 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_COMPANY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'COMPANY', 'AG', '1', false);
        R += S.RunCell('One F', 'COMPANY', 'AG', '2', false);
        R += S.RunCell('One F', 'COMPANY', 'AG', 'E', false);
        R += S.RunCell('One F', 'COMPANY', 'F0', '1', false);
        R += S.RunCell('One F', 'COMPANY', 'F0', '2', false);
        R += S.RunCell('One F', 'COMPANY', 'F0', 'E', false);
        R += S.RunCell('One F', 'COMPANY', 'F1', '1', false);
        R += S.RunCell('One F', 'COMPANY', 'F1', '2', false);
        R += S.RunCell('One F', 'COMPANY', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AG2=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AGE=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F01=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F02=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F0E=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F11=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F12=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F1E=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_RESET_View()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'RESET', 'AG', '1', true);
        R += S.RunCell('One F', 'RESET', 'AG', '2', true);
        R += S.RunCell('One F', 'RESET', 'AG', 'E', true);
        R += S.RunCell('One F', 'RESET', 'F0', '1', true);
        R += S.RunCell('One F', 'RESET', 'F0', '2', true);
        R += S.RunCell('One F', 'RESET', 'F0', 'E', true);
        R += S.RunCell('One F', 'RESET', 'F1', '1', true);
        R += S.RunCell('One F', 'RESET', 'F1', '2', true);
        R += S.RunCell('One F', 'RESET', 'F1', 'E', true);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AG2=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;AGE=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F01=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F02=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F0E=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F11=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F12=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;F1E=10  A!20  B!30  C~a10 a20 a30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DELOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DELOWN', 'AG', '1', false);
        R += S.RunCell('One F', 'DELOWN', 'AG', '2', false);
        R += S.RunCell('One F', 'DELOWN', 'AG', 'E', false);
        R += S.RunCell('One F', 'DELOWN', 'F0', '1', false);
        R += S.RunCell('One F', 'DELOWN', 'F0', '2', false);
        R += S.RunCell('One F', 'DELOWN', 'F0', 'E', false);
        R += S.RunCell('One F', 'DELOWN', 'F1', '1', false);
        R += S.RunCell('One F', 'DELOWN', 'F1', '2', false);
        R += S.RunCell('One F', 'DELOWN', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C~a10 a20 a30 o30~20 30;;AG2=10  A!20  B!30  C~a10 a20 a30 o30~10 30;;AGE=10  A!20  B!30  C~a10 a20 a30 o30~;;F01=10  A!20  B!30  C~a10 a20 a30 o30~20 30;;F02=10  A!20  B!30  C~a10 a20 a30 o30~10 30;;F0E=10  A!20  B!30  C~a10 a20 a30 o30~;;F11=10  A!20  B!30  C~a10 a20 a30 o30~20 30;;F12=10  A!20  B!30  C~a10 a20 a30 o30~10 30;;F1E=10  A!20  B!30  C~a10 a20 a30 o30~;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20', 'AG', '1', false);
        R += S.RunCell('One F', 'DEL20', 'F0', '1', false);
        R += S.RunCell('One F', 'DEL20', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!30  C~a10 a30 o30~10 30;;F01=10  A!30  C~a10 a30 o30~10 30;;F11=10  A!30  C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+FOWN', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+FOWN', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+FOWN', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!30  C~a10 a30 o30~10 30;;F0S=10  A!30  C~a10 a30 o30~10 30;;F1S=10  A!30  C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+FALL', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+FALL', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+FALL', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!30  C~a10 a30 o30~10 30;;F0S=10  A!30  C~a10 a30 o30~10 30;;F1S=10  A!30  C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+HIGH', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+HIGH', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+HIGH', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!1030C~a10 a30 o1030~10 30;;F0S=10  A!1030C~a10 a30 o1030~10 30;;F1S=10  A!30  C~a10 a30 o1030~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+TO10', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+TO10', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+TO10', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!10  C!30  C~a10 a30 a30 o30~10 30;;F0S=10  A!10  C!30  C~a10 a30 a30 o30~10 30;;F1S=10  A!30  C!30  C~a10 a30 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+TO30', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+TO30', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+TO30', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!30  C~a10 a30 o30~10 30;;F0S=10  A!30  C~a10 a30 o30~10 30;;F1S=10  A!30  C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+DESC', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+DESC', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+DESC', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!30  C!10  A~a10 a30 a10 o10~10 30;;F0S=10  A!30  C!10  A~a10 a30 a10 o10~10 30;;F1S=10  A!30  C!10  A~a10 a30 a10 o10~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+KEY', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+KEY', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+KEY', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!30  C!10  A~a10 a30 a10 o10~10 30;;F0S=10  A!30  C!10  A~a10 a30 a10 o10~10 30;;F1S=10  A!30  C!10  A~a10 a30 a10 o10~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+RENHIGH', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+RENHIGH', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+RENHIGH', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!1030C~a10 a30 o1030~10 1030;;F0S=10  A!1030C~a10 a30 o1030~10 1030;;F1S=10  A!30  C~a10 a30 o1030~10 1030;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_DEL20_Then_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'DEL20+MARK', 'AG', 'S', false);
        R += S.RunCell('One F', 'DEL20+MARK', 'F0', 'S', false);
        R += S.RunCell('One F', 'DEL20+MARK', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!30  C~a10 a30 o30~10 30;;F0S=10  A!30  C~a10 a30 o30~10 30;;F1S=10  A!30  C~a10 a30 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15', 'AG', '1', false);
        R += S.RunCell('One F', 'INS15', 'F0', '1', false);
        R += S.RunCell('One F', 'INS15', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!15  M!20  B!30  C~a10 a15 a20 a30 o30~10 15 20 30;;F01=10  A!15  M!20  B!30  C~a10 a15 a20 a30 o30~10 15 20 30;;F11=10  A!15  M!20  B!30  C~a10 a15 a20 a30 o30~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+FOWN', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+FOWN', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+FOWN', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!15  M~a10 a15 o15~10 15 20 30;;F0S=10  A!15  M~a10 a15 o15~10 15 20 30;;F1S=10  A!15  M~a10 a15 o15~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+FALL', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+FALL', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+FALL', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!15  M!20  B!30  C~a10 a15 a20 a30 o30~10 15 20 30;;F0S=10  A!15  M!20  B!30  C~a10 a15 a20 a30 o30~10 15 20 30;;F1S=10  A!15  M!20  B!30  C~a10 a15 a20 a30 o30~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+HIGH', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+HIGH', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+HIGH', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!1015M~a10 a15 o1015~10 15 20 30;;F0S=10  A!1015M~a10 a15 o1015~10 15 20 30;;F1S=10  A!15  M~a10 a15 o1015~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+TO10', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+TO10', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+TO10', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!10  M!15  M!20  B!30  C~a10 a15 a15 a20 a30 o30~10 15 20 30;;F0S=10  A!10  M!15  M!20  B!30  C~a10 a15 a15 a20 a30 o30~10 15 20 30;;F1S=10  A!15  M!15  M!20  B!30  C~a10 a15 a15 a20 a30 o30~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+TO30', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+TO30', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+TO30', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!30  M~a10 a15 o30~10 15 20 30;;F0S=10  A!30  M~a10 a15 o30~10 15 20 30;;F1S=10  A!15  M~a10 a15 o30~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+DESC', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+DESC', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+DESC', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!15  M!10  A~a10 a15 a10 o10~10 15 20 30;;F0S=10  A!15  M!10  A~a10 a15 a10 o10~10 15 20 30;;F1S=10  A!15  M!10  A~a10 a15 a10 o10~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+KEY', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+KEY', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+KEY', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!15  M~a10 a15 o15~10 15 20 30;;F0S=10  A!15  M~a10 a15 o15~10 15 20 30;;F1S=10  A!15  M~a10 a15 o15~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+RENHIGH', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+RENHIGH', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+RENHIGH', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!1015M~a10 a15 o1015~10 20 30 1015;;F0S=10  A!1015M~a10 a15 o1015~10 20 30 1015;;F1S=10  A!15  M~a10 a15 o1015~10 20 30 1015;;');
        Observer.Verify();
    end;

    [Test]
    procedure Fixed_INS15_Then_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('One F', 'INS15+MARK', 'AG', 'S', false);
        R += S.RunCell('One F', 'INS15+MARK', 'F0', 'S', false);
        R += S.RunCell('One F', 'INS15+MARK', 'F1', 'S', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGS=10  A!15  M~a10 a15 o15~10 15 20 30;;F0S=10  A!15  M~a10 a15 o15~10 15 20 30;;F1S=10  A!15  M~a10 a15 o15~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_NONE()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'NONE', 'AG', '1', false);
        R += S.RunCell('Once F', 'NONE', 'F0', '1', false);
        R += S.RunCell('Once F', 'NONE', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o20~10 20 30;;F01=10  A~a10 o20~10 20 30;;F11=10  A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'HIGH', 'AG', '1', false);
        R += S.RunCell('Once F', 'HIGH', 'F0', '1', false);
        R += S.RunCell('Once F', 'HIGH', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010A~a10 o1010~10 20 30;;F01=1010A~a10 o1010~10 20 30;;F11=10  A~a10 o1010~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_ZERO()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'ZERO', 'AG', '1', false);
        R += S.RunCell('Once F', 'ZERO', 'F0', '1', false);
        R += S.RunCell('Once F', 'ZERO', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=0   A~a10 o10~10 20 30;;F01=0   A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'TO10', 'AG', '1', false);
        R += S.RunCell('Once F', 'TO10', 'F0', '1', false);
        R += S.RunCell('Once F', 'TO10', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o20~10 20 30;;F01=10  A~a10 o20~10 20 30;;F11=10  A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'TO30', 'AG', '1', false);
        R += S.RunCell('Once F', 'TO30', 'F0', '1', false);
        R += S.RunCell('Once F', 'TO30', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=30  A~a10 o30~10 20 30;;F01=30  A~a10 o30~10 20 30;;F11=10  A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'RENHIGH', 'AG', '1', false);
        R += S.RunCell('Once F', 'RENHIGH', 'F0', '1', false);
        R += S.RunCell('Once F', 'RENHIGH', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010A~a10 o1010~20 30 1010;;F01=1010A~a10 o1010~20 30 1010;;F11=10  A~a10 o1010~20 30 1010;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_RENMID()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'RENMID', 'AG', '1', false);
        R += S.RunCell('Once F', 'RENMID', 'F0', '1', false);
        R += S.RunCell('Once F', 'RENMID', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=25  A~a10 o30~20 25 30;;F01=25  A~a10 o30~20 25 30;;F11=10  A~a10 o30~20 25 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_RESET()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'RESET', 'AG', '1', false);
        R += S.RunCell('Once F', 'RESET', 'F0', '1', false);
        R += S.RunCell('Once F', 'RESET', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o20~10 20 30;;F01=10  A~a10 o20~10 20 30;;F11=10  A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'KEY', 'AG', '1', false);
        R += S.RunCell('Once F', 'KEY', 'F0', '1', false);
        R += S.RunCell('Once F', 'KEY', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o10~10 20 30;;F01=10  A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'DESC', 'AG', '1', false);
        R += S.RunCell('Once F', 'DESC', 'F0', '1', false);
        R += S.RunCell('Once F', 'DESC', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o10~10 20 30;;F01=10  A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_KEYDESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'KEYDESC', 'AG', '1', false);
        R += S.RunCell('Once F', 'KEYDESC', 'F0', '1', false);
        R += S.RunCell('Once F', 'KEYDESC', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o30~10 20 30;;F01=10  A~a10 o30~10 20 30;;F11=10  A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'FOWN', 'AG', '1', false);
        R += S.RunCell('Once F', 'FOWN', 'F0', '1', false);
        R += S.RunCell('Once F', 'FOWN', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o10~10 20 30;;F01=10  A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_F30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'F30', 'AG', '1', false);
        R += S.RunCell('Once F', 'F30', 'F0', '1', false);
        R += S.RunCell('Once F', 'F30', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o30~10 20 30;;F01=10  A~a10 o30~10 20 30;;F11=10  A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_FNOT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'FNOT', 'AG', '1', false);
        R += S.RunCell('Once F', 'FNOT', 'F0', '1', false);
        R += S.RunCell('Once F', 'FNOT', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o30~10 20 30;;F01=10  A~a10 o30~10 20 30;;F11=10  A~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'FALL', 'AG', '1', false);
        R += S.RunCell('Once F', 'FALL', 'F0', '1', false);
        R += S.RunCell('Once F', 'FALL', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o20~10 20 30;;F01=10  A~a10 o20~10 20 30;;F11=10  A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'MARK', 'AG', '1', false);
        R += S.RunCell('Once F', 'MARK', 'F0', '1', false);
        R += S.RunCell('Once F', 'MARK', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o10~10 20 30;;F01=10  A~a10 o10~10 20 30;;F11=10  A~a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_NEXT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'NEXT', 'AG', '1', false);
        R += S.RunCell('Once F', 'NEXT', 'F0', '1', false);
        R += S.RunCell('Once F', 'NEXT', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=20  B~a10 o30~10 20 30;;F01=20  B~a10 o30~10 20 30;;F11=10  B~a10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_COMPANY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'COMPANY', 'AG', '1', false);
        R += S.RunCell('Once F', 'COMPANY', 'F0', '1', false);
        R += S.RunCell('Once F', 'COMPANY', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o20~10 20 30;;F01=10  A~a10 o20~10 20 30;;F11=10  A~a10 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_DELOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'DELOWN', 'AG', '1', false);
        R += S.RunCell('Once F', 'DELOWN', 'F0', '1', false);
        R += S.RunCell('Once F', 'DELOWN', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o20~20 30;;F01=10  A~a10 o20~20 30;;F11=10  A~a10 o20~20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_DEL20()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'DEL20', 'AG', '1', false);
        R += S.RunCell('Once F', 'DEL20', 'F0', '1', false);
        R += S.RunCell('Once F', 'DEL20', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o30~10 30;;F01=10  A~a10 o30~10 30;;F11=10  A~a10 o30~10 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedOnce_INS15()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Once F', 'INS15', 'AG', '1', false);
        R += S.RunCell('Once F', 'INS15', 'F0', '1', false);
        R += S.RunCell('Once F', 'INS15', 'F1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A~a10 o15~10 15 20 30;;F01=10  A~a10 o15~10 15 20 30;;F11=10  A~a10 o15~10 15 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_NONE()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'NONE', 'AG', '1', false);
        R += S.RunCell('Two F', 'NONE', 'AG', '2', false);
        R += S.RunCell('Two F', 'NONE', 'F0', '1', false);
        R += S.RunCell('Two F', 'NONE', 'F1', '1', false);
        R += S.RunCell('Two F', 'NONE', 'LG', '1', false);
        R += S.RunCell('Two F', 'NONE', 'LG', '2', false);
        R += S.RunCell('Two F', 'NONE', 'L0', '1', false);
        R += S.RunCell('Two F', 'NONE', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'HIGH', 'AG', '1', false);
        R += S.RunCell('Two F', 'HIGH', 'AG', '2', false);
        R += S.RunCell('Two F', 'HIGH', 'F0', '1', false);
        R += S.RunCell('Two F', 'HIGH', 'F1', '1', false);
        R += S.RunCell('Two F', 'HIGH', 'LG', '1', false);
        R += S.RunCell('Two F', 'HIGH', 'LG', '2', false);
        R += S.RunCell('Two F', 'HIGH', 'L0', '1', false);
        R += S.RunCell('Two F', 'HIGH', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o1010~10 20 30;;AG2=10  A!1020B#110 a!120 b!210 c!310 d!320 e~a10 a20 l110 l120 l210 l310 l320 o1020~10 20 30;;F01=1010A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o1010~10 20 30;;F11=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o1010~10 20 30;;LG1=10  A!20  B!30  C#1110a~a10 a20 a30 l110 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!1120b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10  A!20  B!30  C#1110a~a10 a20 a30 l110 o30~10 20 30;;L11=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_ZERO()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'ZERO', 'AG', '1', false);
        R += S.RunCell('Two F', 'ZERO', 'AG', '2', false);
        R += S.RunCell('Two F', 'ZERO', 'F0', '1', false);
        R += S.RunCell('Two F', 'ZERO', 'F1', '1', false);
        R += S.RunCell('Two F', 'ZERO', 'LG', '1', false);
        R += S.RunCell('Two F', 'ZERO', 'LG', '2', false);
        R += S.RunCell('Two F', 'ZERO', 'L0', '1', false);
        R += S.RunCell('Two F', 'ZERO', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=0   A!10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!0   B!10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=0   A!10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A!10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#0   a!110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!0   b!110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#0   a!110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'TO10', 'AG', '1', false);
        R += S.RunCell('Two F', 'TO10', 'AG', '2', false);
        R += S.RunCell('Two F', 'TO10', 'F0', '1', false);
        R += S.RunCell('Two F', 'TO10', 'F1', '1', false);
        R += S.RunCell('Two F', 'TO10', 'LG', '1', false);
        R += S.RunCell('Two F', 'TO10', 'LG', '2', false);
        R += S.RunCell('Two F', 'TO10', 'L0', '1', false);
        R += S.RunCell('Two F', 'TO10', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!10  B!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!110 b!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'TO30', 'AG', '1', false);
        R += S.RunCell('Two F', 'TO30', 'AG', '2', false);
        R += S.RunCell('Two F', 'TO30', 'F0', '1', false);
        R += S.RunCell('Two F', 'TO30', 'F1', '1', false);
        R += S.RunCell('Two F', 'TO30', 'LG', '1', false);
        R += S.RunCell('Two F', 'TO30', 'LG', '2', false);
        R += S.RunCell('Two F', 'TO30', 'L0', '1', false);
        R += S.RunCell('Two F', 'TO30', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=30  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!30  B#110 a!120 b!210 c!310 d!320 e~a10 a20 l110 l120 l210 l310 l320 o30~10 20 30;;F01=30  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#320 a~a10 a20 a30 l110 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!320 b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10  A!20  B!30  C#320 a~a10 a20 a30 l110 o30~10 20 30;;L11=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'RENHIGH', 'AG', '1', false);
        R += S.RunCell('Two F', 'RENHIGH', 'AG', '2', false);
        R += S.RunCell('Two F', 'RENHIGH', 'F0', '1', false);
        R += S.RunCell('Two F', 'RENHIGH', 'F1', '1', false);
        R += S.RunCell('Two F', 'RENHIGH', 'LG', '1', false);
        R += S.RunCell('Two F', 'RENHIGH', 'LG', '2', false);
        R += S.RunCell('Two F', 'RENHIGH', 'L0', '1', false);
        R += S.RunCell('Two F', 'RENHIGH', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o1010~20 30 1010;;AG2=10  A!1020B#110 a!120 b!210 c!310 d!320 e~a10 a20 l110 l120 l210 l310 l320 o1020~10 30 1020;;F01=1010A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o1010~20 30 1010;;F11=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o1010~20 30 1010;;LG1=10  A!20  B!30  C#1110a~a10 a20 a30 l110 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!1120b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10  A!20  B!30  C#1110a~a10 a20 a30 l110 o30~10 20 30;;L11=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_RENMID()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'RENMID', 'AG', '1', false);
        R += S.RunCell('Two F', 'RENMID', 'AG', '2', false);
        R += S.RunCell('Two F', 'RENMID', 'F0', '1', false);
        R += S.RunCell('Two F', 'RENMID', 'F1', '1', false);
        R += S.RunCell('Two F', 'RENMID', 'LG', '1', false);
        R += S.RunCell('Two F', 'RENMID', 'LG', '2', false);
        R += S.RunCell('Two F', 'RENMID', 'L0', '1', false);
        R += S.RunCell('Two F', 'RENMID', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=25  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~20 25 30;;AG2=10  A!25  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 25 30;;F01=25  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~20 25 30;;F11=10  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~20 25 30;;LG1=10  A!20  B!30  C#115 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!115 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#115 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_RESET()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'RESET', 'AG', '1', false);
        R += S.RunCell('Two F', 'RESET', 'AG', '2', false);
        R += S.RunCell('Two F', 'RESET', 'F0', '1', false);
        R += S.RunCell('Two F', 'RESET', 'F1', '1', false);
        R += S.RunCell('Two F', 'RESET', 'LG', '1', false);
        R += S.RunCell('Two F', 'RESET', 'LG', '2', false);
        R += S.RunCell('Two F', 'RESET', 'L0', '1', false);
        R += S.RunCell('Two F', 'RESET', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'KEY', 'AG', '1', false);
        R += S.RunCell('Two F', 'KEY', 'AG', '2', false);
        R += S.RunCell('Two F', 'KEY', 'F0', '1', false);
        R += S.RunCell('Two F', 'KEY', 'F1', '1', false);
        R += S.RunCell('Two F', 'KEY', 'LG', '1', false);
        R += S.RunCell('Two F', 'KEY', 'LG', '2', false);
        R += S.RunCell('Two F', 'KEY', 'L0', '1', false);
        R += S.RunCell('Two F', 'KEY', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;AG2=10  A!20  B!30  C!10  A#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 a10 l110 l120 l210 l310 l320 o10~10 20 30;;F01=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;F11=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;LG1=10  A!20  B!30  C#110 a!310 d~a10 a20 a30 l110 l310 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!320 e!210 c!110 a!310 d~a10 a20 a30 l110 l120 l320 l210 l110 l310 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!310 d~a10 a20 a30 l110 l310 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!310 d~a10 a20 a30 l110 l310 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'DESC', 'AG', '1', false);
        R += S.RunCell('Two F', 'DESC', 'AG', '2', false);
        R += S.RunCell('Two F', 'DESC', 'F0', '1', false);
        R += S.RunCell('Two F', 'DESC', 'F1', '1', false);
        R += S.RunCell('Two F', 'DESC', 'LG', '1', false);
        R += S.RunCell('Two F', 'DESC', 'LG', '2', false);
        R += S.RunCell('Two F', 'DESC', 'L0', '1', false);
        R += S.RunCell('Two F', 'DESC', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;AG2=10  A!20  B!10  A#110 a!120 b!210 c!310 d!320 e~a10 a20 a10 l110 l120 l210 l310 l320 o10~10 20 30;;F01=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;F11=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;LG1=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!110 a~a10 a20 a30 l110 l120 l110 o30~10 20 30;;L01=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;L11=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_KEYDESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'KEYDESC', 'AG', '1', false);
        R += S.RunCell('Two F', 'KEYDESC', 'AG', '2', false);
        R += S.RunCell('Two F', 'KEYDESC', 'F0', '1', false);
        R += S.RunCell('Two F', 'KEYDESC', 'F1', '1', false);
        R += S.RunCell('Two F', 'KEYDESC', 'LG', '1', false);
        R += S.RunCell('Two F', 'KEYDESC', 'LG', '2', false);
        R += S.RunCell('Two F', 'KEYDESC', 'L0', '1', false);
        R += S.RunCell('Two F', 'KEYDESC', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!30  C!20  B#110 a!120 b!210 c!310 d!320 e~a10 a30 a20 l110 l120 l210 l310 l320 o20~10 20 30;;AG2=10  A!20  B#110 a!120 b!210 c!310 d!320 e~a10 a20 l110 l120 l210 l310 l320 o20~10 20 30;;F01=10  A!30  C!20  B#110 a!120 b!210 c!310 d!320 e~a10 a30 a20 l110 l120 l210 l310 l320 o20~10 20 30;;F11=10  A!30  C!20  B#110 a!120 b!210 c!310 d!320 e~a10 a30 a20 l110 l120 l210 l310 l320 o20~10 20 30;;LG1=10  A!20  B!30  C#110 a!310 d!210 c!120 b!320 e~a10 a20 a30 l110 l310 l210 l120 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!320 e~a10 a20 a30 l110 l120 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!310 d!210 c!120 b!320 e~a10 a20 a30 l110 l310 l210 l120 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!310 d!210 c!120 b!320 e~a10 a20 a30 l110 l310 l210 l120 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'FOWN', 'AG', '1', false);
        R += S.RunCell('Two F', 'FOWN', 'AG', '2', false);
        R += S.RunCell('Two F', 'FOWN', 'F0', '1', false);
        R += S.RunCell('Two F', 'FOWN', 'F1', '1', false);
        R += S.RunCell('Two F', 'FOWN', 'LG', '1', false);
        R += S.RunCell('Two F', 'FOWN', 'LG', '2', false);
        R += S.RunCell('Two F', 'FOWN', 'L0', '1', false);
        R += S.RunCell('Two F', 'FOWN', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;AG2=10  A!20  B#110 a!120 b!210 c!310 d!320 e~a10 a20 l110 l120 l210 l310 l320 o20~10 20 30;;F01=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;F11=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;LG1=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;L11=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_F30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'F30', 'AG', '1', false);
        R += S.RunCell('Two F', 'F30', 'AG', '2', false);
        R += S.RunCell('Two F', 'F30', 'F0', '1', false);
        R += S.RunCell('Two F', 'F30', 'F1', '1', false);
        R += S.RunCell('Two F', 'F30', 'LG', '1', false);
        R += S.RunCell('Two F', 'F30', 'LG', '2', false);
        R += S.RunCell('Two F', 'F30', 'L0', '1', false);
        R += S.RunCell('Two F', 'F30', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#110 a!320 e~a10 a20 a30 l110 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!320 e~a10 a20 a30 l110 l120 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!320 e~a10 a20 a30 l110 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!320 e~a10 a20 a30 l110 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_FNOT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'FNOT', 'AG', '1', false);
        R += S.RunCell('Two F', 'FNOT', 'AG', '2', false);
        R += S.RunCell('Two F', 'FNOT', 'F0', '1', false);
        R += S.RunCell('Two F', 'FNOT', 'F1', '1', false);
        R += S.RunCell('Two F', 'FNOT', 'LG', '1', false);
        R += S.RunCell('Two F', 'FNOT', 'LG', '2', false);
        R += S.RunCell('Two F', 'FNOT', 'L0', '1', false);
        R += S.RunCell('Two F', 'FNOT', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#110 a!210 c!310 d!320 e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!210 c!310 d!320 e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!210 c!310 d!320 e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'FALL', 'AG', '1', false);
        R += S.RunCell('Two F', 'FALL', 'AG', '2', false);
        R += S.RunCell('Two F', 'FALL', 'F0', '1', false);
        R += S.RunCell('Two F', 'FALL', 'F1', '1', false);
        R += S.RunCell('Two F', 'FALL', 'LG', '1', false);
        R += S.RunCell('Two F', 'FALL', 'LG', '2', false);
        R += S.RunCell('Two F', 'FALL', 'L0', '1', false);
        R += S.RunCell('Two F', 'FALL', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'MARK', 'AG', '1', false);
        R += S.RunCell('Two F', 'MARK', 'AG', '2', false);
        R += S.RunCell('Two F', 'MARK', 'F0', '1', false);
        R += S.RunCell('Two F', 'MARK', 'F1', '1', false);
        R += S.RunCell('Two F', 'MARK', 'LG', '1', false);
        R += S.RunCell('Two F', 'MARK', 'LG', '2', false);
        R += S.RunCell('Two F', 'MARK', 'L0', '1', false);
        R += S.RunCell('Two F', 'MARK', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;AG2=10  A!20  B#110 a!120 b!210 c!310 d!320 e~a10 a20 l110 l120 l210 l310 l320 o20~10 20 30;;F01=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;F11=10  A#110 a!120 b!210 c!310 d!320 e~a10 l110 l120 l210 l310 l320 o10~10 20 30;;LG1=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b~a10 a20 a30 l110 l120 o30~10 20 30;;L01=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;L11=10  A!20  B!30  C#110 a~a10 a20 a30 l110 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_NEXT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'NEXT', 'AG', '1', false);
        R += S.RunCell('Two F', 'NEXT', 'AG', '2', false);
        R += S.RunCell('Two F', 'NEXT', 'F0', '1', false);
        R += S.RunCell('Two F', 'NEXT', 'F1', '1', false);
        R += S.RunCell('Two F', 'NEXT', 'LG', '1', false);
        R += S.RunCell('Two F', 'NEXT', 'LG', '2', false);
        R += S.RunCell('Two F', 'NEXT', 'L0', '1', false);
        R += S.RunCell('Two F', 'NEXT', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 l110 l120 l210 l310 l320 o30~10 20 30;;F01=20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#120 b!210 c!310 d!320 e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!210 c!310 d!320 e~a10 a20 a30 l110 l120 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#120 b!210 c!310 d!320 e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 b!210 c!310 d!320 e~a10 a20 a30 l110 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_COMPANY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'COMPANY', 'AG', '1', false);
        R += S.RunCell('Two F', 'COMPANY', 'AG', '2', false);
        R += S.RunCell('Two F', 'COMPANY', 'F0', '1', false);
        R += S.RunCell('Two F', 'COMPANY', 'F1', '1', false);
        R += S.RunCell('Two F', 'COMPANY', 'LG', '1', false);
        R += S.RunCell('Two F', 'COMPANY', 'LG', '2', false);
        R += S.RunCell('Two F', 'COMPANY', 'L0', '1', false);
        R += S.RunCell('Two F', 'COMPANY', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;AG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;F11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedTwo_DELOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Two F', 'DELOWN', 'AG', '1', false);
        R += S.RunCell('Two F', 'DELOWN', 'AG', '2', false);
        R += S.RunCell('Two F', 'DELOWN', 'F0', '1', false);
        R += S.RunCell('Two F', 'DELOWN', 'F1', '1', false);
        R += S.RunCell('Two F', 'DELOWN', 'LG', '1', false);
        R += S.RunCell('Two F', 'DELOWN', 'LG', '2', false);
        R += S.RunCell('Two F', 'DELOWN', 'L0', '1', false);
        R += S.RunCell('Two F', 'DELOWN', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~20 30;;AG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 30;;F01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~20 30;;F11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~20 30;;LG1=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;LG2=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L01=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;L11=10  A!20  B!30  C#110 a!120 b!210 c!310 d!320 e~a10 a20 a30 l110 l120 l210 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_NONE()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'NONE', 'AG', '1', false);
        R += S.RunCell('Nested F', 'NONE', 'AG', '2', false);
        R += S.RunCell('Nested F', 'NONE', 'F0', '1', false);
        R += S.RunCell('Nested F', 'NONE', 'F1', '1', false);
        R += S.RunCell('Nested F', 'NONE', 'LG', '1', false);
        R += S.RunCell('Nested F', 'NONE', 'LG', '2', false);
        R += S.RunCell('Nested F', 'NONE', 'L0', '1', false);
        R += S.RunCell('Nested F', 'NONE', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_HIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'HIGH', 'AG', '1', false);
        R += S.RunCell('Nested F', 'HIGH', 'AG', '2', false);
        R += S.RunCell('Nested F', 'HIGH', 'F0', '1', false);
        R += S.RunCell('Nested F', 'HIGH', 'F1', '1', false);
        R += S.RunCell('Nested F', 'HIGH', 'LG', '1', false);
        R += S.RunCell('Nested F', 'HIGH', 'LG', '2', false);
        R += S.RunCell('Nested F', 'HIGH', 'L0', '1', false);
        R += S.RunCell('Nested F', 'HIGH', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010A#~a10 o1010~10 20 30;;AG2=10  A110 a!120 b#!1020B#~a10 l110 l120 a20 o1020~10 20 30;;F01=1010A#~a10 o1010~10 20 30;;F11=10  A#~a10 o1010~10 20 30;;LG1=10  A1110a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!1120b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A1110a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_ZERO()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'ZERO', 'AG', '1', false);
        R += S.RunCell('Nested F', 'ZERO', 'AG', '2', false);
        R += S.RunCell('Nested F', 'ZERO', 'F0', '1', false);
        R += S.RunCell('Nested F', 'ZERO', 'F1', '1', false);
        R += S.RunCell('Nested F', 'ZERO', 'LG', '1', false);
        R += S.RunCell('Nested F', 'ZERO', 'LG', '2', false);
        R += S.RunCell('Nested F', 'ZERO', 'L0', '1', false);
        R += S.RunCell('Nested F', 'ZERO', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=0   A#!10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!0   B#!10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=0   A#!10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10  A#!10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10  A0   a!110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!0   b!110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A0   a!110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_TO10()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'TO10', 'AG', '1', false);
        R += S.RunCell('Nested F', 'TO10', 'AG', '2', false);
        R += S.RunCell('Nested F', 'TO10', 'F0', '1', false);
        R += S.RunCell('Nested F', 'TO10', 'F1', '1', false);
        R += S.RunCell('Nested F', 'TO10', 'LG', '1', false);
        R += S.RunCell('Nested F', 'TO10', 'LG', '2', false);
        R += S.RunCell('Nested F', 'TO10', 'L0', '1', false);
        R += S.RunCell('Nested F', 'TO10', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!10  B110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!110 b!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_TO30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'TO30', 'AG', '1', false);
        R += S.RunCell('Nested F', 'TO30', 'AG', '2', false);
        R += S.RunCell('Nested F', 'TO30', 'F0', '1', false);
        R += S.RunCell('Nested F', 'TO30', 'F1', '1', false);
        R += S.RunCell('Nested F', 'TO30', 'LG', '1', false);
        R += S.RunCell('Nested F', 'TO30', 'LG', '2', false);
        R += S.RunCell('Nested F', 'TO30', 'L0', '1', false);
        R += S.RunCell('Nested F', 'TO30', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=30  A310 d!320 e#~a10 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!30  B310 d!320 e#~a10 l110 l120 a20 l310 l320 o30~10 20 30;;F01=30  A310 d!320 e#~a10 l310 l320 o30~10 20 30;;F11=10  A310 d!320 e#~a10 l310 l320 o30~10 20 30;;LG1=10  A320 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!320 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A320 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_RENHIGH()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'RENHIGH', 'AG', '1', false);
        R += S.RunCell('Nested F', 'RENHIGH', 'AG', '2', false);
        R += S.RunCell('Nested F', 'RENHIGH', 'F0', '1', false);
        R += S.RunCell('Nested F', 'RENHIGH', 'F1', '1', false);
        R += S.RunCell('Nested F', 'RENHIGH', 'LG', '1', false);
        R += S.RunCell('Nested F', 'RENHIGH', 'LG', '2', false);
        R += S.RunCell('Nested F', 'RENHIGH', 'L0', '1', false);
        R += S.RunCell('Nested F', 'RENHIGH', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=1010A#~a10 o1010~20 30 1010;;AG2=10  A110 a!120 b#!1020B#~a10 l110 l120 a20 o1020~10 30 1020;;F01=1010A#~a10 o1010~20 30 1010;;F11=10  A#~a10 o1010~20 30 1010;;LG1=10  A1110a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!1120b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A1110a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_RENMID()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'RENMID', 'AG', '1', false);
        R += S.RunCell('Nested F', 'RENMID', 'AG', '2', false);
        R += S.RunCell('Nested F', 'RENMID', 'F0', '1', false);
        R += S.RunCell('Nested F', 'RENMID', 'F1', '1', false);
        R += S.RunCell('Nested F', 'RENMID', 'LG', '1', false);
        R += S.RunCell('Nested F', 'RENMID', 'LG', '2', false);
        R += S.RunCell('Nested F', 'RENMID', 'L0', '1', false);
        R += S.RunCell('Nested F', 'RENMID', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=25  A#!30  C310 d!320 e#~a10 a30 l310 l320 o30~20 25 30;;AG2=10  A110 a!120 b#!25  B#!30  C310 d!320 e#~a10 l110 l120 a20 a30 l310 l320 o30~10 25 30;;F01=25  A#!30  C310 d!320 e#~a10 a30 l310 l320 o30~20 25 30;;F11=10  A#!30  C310 d!320 e#~a10 a30 l310 l320 o30~20 25 30;;LG1=10  A115 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!115 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A115 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_RESET()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'RESET', 'AG', '1', false);
        R += S.RunCell('Nested F', 'RESET', 'AG', '2', false);
        R += S.RunCell('Nested F', 'RESET', 'F0', '1', false);
        R += S.RunCell('Nested F', 'RESET', 'F1', '1', false);
        R += S.RunCell('Nested F', 'RESET', 'LG', '1', false);
        R += S.RunCell('Nested F', 'RESET', 'LG', '2', false);
        R += S.RunCell('Nested F', 'RESET', 'L0', '1', false);
        R += S.RunCell('Nested F', 'RESET', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10  A110 a!120 b!210 c!310 d!320 e#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 l210 l310 l320 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b!210 c!310 d!320 e#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 l210 l310 l320 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a!120 b!210 c!310 d!320 e#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 l210 l310 l320 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!120 b!210 c!310 d!320 e#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 l210 l310 l320 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_KEY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'KEY', 'AG', '1', false);
        R += S.RunCell('Nested F', 'KEY', 'AG', '2', false);
        R += S.RunCell('Nested F', 'KEY', 'F0', '1', false);
        R += S.RunCell('Nested F', 'KEY', 'F1', '1', false);
        R += S.RunCell('Nested F', 'KEY', 'LG', '1', false);
        R += S.RunCell('Nested F', 'KEY', 'LG', '2', false);
        R += S.RunCell('Nested F', 'KEY', 'L0', '1', false);
        R += S.RunCell('Nested F', 'KEY', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#!10  A110 a!120 b#~a10 l110 l120 a20 l210 a30 l310 l320 a10 l110 l120 o10~10 20 30;;F01=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;F11=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;LG1=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b!110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_DESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'DESC', 'AG', '1', false);
        R += S.RunCell('Nested F', 'DESC', 'AG', '2', false);
        R += S.RunCell('Nested F', 'DESC', 'F0', '1', false);
        R += S.RunCell('Nested F', 'DESC', 'F1', '1', false);
        R += S.RunCell('Nested F', 'DESC', 'LG', '1', false);
        R += S.RunCell('Nested F', 'DESC', 'LG', '2', false);
        R += S.RunCell('Nested F', 'DESC', 'L0', '1', false);
        R += S.RunCell('Nested F', 'DESC', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#!10  A110 a!120 b#~a10 l110 l120 a20 l210 a10 l110 l120 o10~10 20 30;;F01=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;F11=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;LG1=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b!110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_KEYDESC()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'KEYDESC', 'AG', '1', false);
        R += S.RunCell('Nested F', 'KEYDESC', 'AG', '2', false);
        R += S.RunCell('Nested F', 'KEYDESC', 'F0', '1', false);
        R += S.RunCell('Nested F', 'KEYDESC', 'F1', '1', false);
        R += S.RunCell('Nested F', 'KEYDESC', 'LG', '1', false);
        R += S.RunCell('Nested F', 'KEYDESC', 'LG', '2', false);
        R += S.RunCell('Nested F', 'KEYDESC', 'L0', '1', false);
        R += S.RunCell('Nested F', 'KEYDESC', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!30  C310 d!320 e#!20  B210 c#~a10 l110 l120 a30 l310 l320 a20 l210 o20~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#~a10 l110 l120 a20 l210 o20~10 20 30;;F01=10  A110 a!120 b#!30  C310 d!320 e#!20  B210 c#~a10 l110 l120 a30 l310 l320 a20 l210 o20~10 20 30;;F11=10  A110 a!120 b#!30  C310 d!320 e#!20  B210 c#~a10 l110 l120 a30 l310 l320 a20 l210 o20~10 20 30;;LG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_FOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'FOWN', 'AG', '1', false);
        R += S.RunCell('Nested F', 'FOWN', 'AG', '2', false);
        R += S.RunCell('Nested F', 'FOWN', 'F0', '1', false);
        R += S.RunCell('Nested F', 'FOWN', 'F1', '1', false);
        R += S.RunCell('Nested F', 'FOWN', 'LG', '1', false);
        R += S.RunCell('Nested F', 'FOWN', 'LG', '2', false);
        R += S.RunCell('Nested F', 'FOWN', 'L0', '1', false);
        R += S.RunCell('Nested F', 'FOWN', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#~a10 l110 l120 a20 l210 o20~10 20 30;;F01=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;F11=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;LG1=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_F30()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'F30', 'AG', '1', false);
        R += S.RunCell('Nested F', 'F30', 'AG', '2', false);
        R += S.RunCell('Nested F', 'F30', 'F0', '1', false);
        R += S.RunCell('Nested F', 'F30', 'F1', '1', false);
        R += S.RunCell('Nested F', 'F30', 'LG', '1', false);
        R += S.RunCell('Nested F', 'F30', 'LG', '2', false);
        R += S.RunCell('Nested F', 'F30', 'L0', '1', false);
        R += S.RunCell('Nested F', 'F30', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!30  C310 d!320 e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10  A110 a!120 b#!30  C310 d!320 e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;F11=10  A110 a!120 b#!30  C310 d!320 e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;LG1=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_FNOT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'FNOT', 'AG', '1', false);
        R += S.RunCell('Nested F', 'FNOT', 'AG', '2', false);
        R += S.RunCell('Nested F', 'FNOT', 'F0', '1', false);
        R += S.RunCell('Nested F', 'FNOT', 'F1', '1', false);
        R += S.RunCell('Nested F', 'FNOT', 'LG', '1', false);
        R += S.RunCell('Nested F', 'FNOT', 'LG', '2', false);
        R += S.RunCell('Nested F', 'FNOT', 'L0', '1', false);
        R += S.RunCell('Nested F', 'FNOT', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!30  C310 d!320 e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10  A110 a!120 b#!30  C310 d!320 e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;F11=10  A110 a!120 b#!30  C310 d!320 e#~a10 l110 l120 a30 l310 l320 o30~10 20 30;;LG1=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_FALL()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'FALL', 'AG', '1', false);
        R += S.RunCell('Nested F', 'FALL', 'AG', '2', false);
        R += S.RunCell('Nested F', 'FALL', 'F0', '1', false);
        R += S.RunCell('Nested F', 'FALL', 'F1', '1', false);
        R += S.RunCell('Nested F', 'FALL', 'LG', '1', false);
        R += S.RunCell('Nested F', 'FALL', 'LG', '2', false);
        R += S.RunCell('Nested F', 'FALL', 'L0', '1', false);
        R += S.RunCell('Nested F', 'FALL', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_MARK()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'MARK', 'AG', '1', false);
        R += S.RunCell('Nested F', 'MARK', 'AG', '2', false);
        R += S.RunCell('Nested F', 'MARK', 'F0', '1', false);
        R += S.RunCell('Nested F', 'MARK', 'F1', '1', false);
        R += S.RunCell('Nested F', 'MARK', 'LG', '1', false);
        R += S.RunCell('Nested F', 'MARK', 'LG', '2', false);
        R += S.RunCell('Nested F', 'MARK', 'L0', '1', false);
        R += S.RunCell('Nested F', 'MARK', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#~a10 l110 l120 a20 l210 o20~10 20 30;;F01=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;F11=10  A110 a!120 b#~a10 l110 l120 o10~10 20 30;;LG1=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_NEXT()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'NEXT', 'AG', '1', false);
        R += S.RunCell('Nested F', 'NEXT', 'AG', '2', false);
        R += S.RunCell('Nested F', 'NEXT', 'F0', '1', false);
        R += S.RunCell('Nested F', 'NEXT', 'F1', '1', false);
        R += S.RunCell('Nested F', 'NEXT', 'LG', '1', false);
        R += S.RunCell('Nested F', 'NEXT', 'LG', '2', false);
        R += S.RunCell('Nested F', 'NEXT', 'L0', '1', false);
        R += S.RunCell('Nested F', 'NEXT', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=20  B210 c#!30  C310 d!320 e#~a10 l210 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!30  C310 d!320 e#~a10 l110 l120 a20 l310 l320 o30~10 20 30;;F01=20  B210 c#!30  C310 d!320 e#~a10 l210 a30 l310 l320 o30~10 20 30;;F11=10  B210 c#!30  C310 d!320 e#~a10 l210 a30 l310 l320 o30~10 20 30;;LG1=10  A120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_COMPANY()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'COMPANY', 'AG', '1', false);
        R += S.RunCell('Nested F', 'COMPANY', 'AG', '2', false);
        R += S.RunCell('Nested F', 'COMPANY', 'F0', '1', false);
        R += S.RunCell('Nested F', 'COMPANY', 'F1', '1', false);
        R += S.RunCell('Nested F', 'COMPANY', 'LG', '1', false);
        R += S.RunCell('Nested F', 'COMPANY', 'LG', '2', false);
        R += S.RunCell('Nested F', 'COMPANY', 'L0', '1', false);
        R += S.RunCell('Nested F', 'COMPANY', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;AG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;F11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure FixedNested_DELOWN()
    var
        S: Codeunit "XTF State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell('Nested F', 'DELOWN', 'AG', '1', false);
        R += S.RunCell('Nested F', 'DELOWN', 'AG', '2', false);
        R += S.RunCell('Nested F', 'DELOWN', 'F0', '1', false);
        R += S.RunCell('Nested F', 'DELOWN', 'F1', '1', false);
        R += S.RunCell('Nested F', 'DELOWN', 'LG', '1', false);
        R += S.RunCell('Nested F', 'DELOWN', 'LG', '2', false);
        R += S.RunCell('Nested F', 'DELOWN', 'L0', '1', false);
        R += S.RunCell('Nested F', 'DELOWN', 'L1', '1', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~20 30;;AG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 30;;F01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~20 30;;F11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~20 30;;LG1=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;LG2=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L01=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;L11=10  A110 a!120 b#!20  B210 c#!30  C310 d!320 e#~a10 l110 l120 a20 l210 a30 l310 l320 o30~10 20 30;;');
        Observer.Verify();
    end;
}
