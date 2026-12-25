// CLAIM: an export whose trigger writes the record of its table element gives the measured text, trigger order and table rows.
// Each cell is "<place><turn>=<exported>~<triggers>~<Ids in the table afterwards>;;": place AG (OnAfterGetRecord), F0 or F1
// (OnBeforePassField of the first or second column), turn 1, 2 (that record) or E (every record).
// The "Text" tests export a VariableText port, the "Xml" tests an XML port over the same element.
codeunit 61935 "LT XTS Write Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure NONE_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'NONE', 'AG', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure NONE_View_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'NONE', 'AG', 'E', true);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure HIGH_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'HIGH', 'AG', '1', false);
        R += S.RunCell(false, 'HIGH', 'AG', '2', false);
        R += S.RunCell(false, 'HIGH', 'AG', 'E', false);
        R += S.RunCell(false, 'HIGH', 'F0', '1', false);
        R += S.RunCell(false, 'HIGH', 'F0', '2', false);
        R += S.RunCell(false, 'HIGH', 'F0', 'E', false);
        R += S.RunCell(false, 'HIGH', 'F1', '1', false);
        R += S.RunCell(false, 'HIGH', 'F1', '2', false);
        R += S.RunCell(false, 'HIGH', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:1010 f1:1010 o1010~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:1020 f1:1020 o1020~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:1010 f1:1010 o1010~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:1010 o1010~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:1020 o1020~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:1010 o1010~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o1010~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 o1020~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o1010~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure ZERO_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'ZERO', 'AG', '1', false);
        R += S.RunCell(false, 'ZERO', 'AG', '2', false);
        R += S.RunCell(false, 'ZERO', 'AG', 'E', false);
        R += S.RunCell(false, 'ZERO', 'F0', '1', false);
        R += S.RunCell(false, 'ZERO', 'F0', '2', false);
        R += S.RunCell(false, 'ZERO', 'F0', 'E', false);
        R += S.RunCell(false, 'ZERO', 'F1', '1', false);
        R += S.RunCell(false, 'ZERO', 'F1', '2', false);
        R += S.RunCell(false, 'ZERO', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:0 f1:0 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:0 f1:0 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:0 f1:0 a10 f0:0 f1:0 a10 f0:0 f1:0 a10 f0:0 f1:0 a10 f0:0 f1:0 a10 f0:0 f1:0 a10 o10~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:0 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:0 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:0 a10 f0:10 f1:0 a10 f0:10 f1:0 a10 f0:10 f1:0 a10 f0:10 f1:0 a10 f0:10 f1:0 a10 o10~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a10 f0:10 f1:10 a10 f0:10 f1:10 a10 f0:10 f1:10 a10 f0:10 f1:10 a10 f0:10 f1:10 a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure TO10_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'TO10', 'AG', '1', false);
        R += S.RunCell(false, 'TO10', 'AG', '2', false);
        R += S.RunCell(false, 'TO10', 'AG', 'E', false);
        R += S.RunCell(false, 'TO10', 'F0', '1', false);
        R += S.RunCell(false, 'TO10', 'F0', '2', false);
        R += S.RunCell(false, 'TO10', 'F0', 'E', false);
        R += S.RunCell(false, 'TO10', 'F1', '1', false);
        R += S.RunCell(false, 'TO10', 'F1', '2', false);
        R += S.RunCell(false, 'TO10', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:10 f1:10 a20 o20~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:10 a20 o20~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a20 f0:20 f1:20 a20 f0:20 f1:20 a20 f0:20 f1:20 a20 f0:20 f1:20 a20 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure TO30_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'TO30', 'AG', '1', false);
        R += S.RunCell(false, 'TO30', 'AG', '2', false);
        R += S.RunCell(false, 'TO30', 'AG', 'E', false);
        R += S.RunCell(false, 'TO30', 'F0', '1', false);
        R += S.RunCell(false, 'TO30', 'F0', '2', false);
        R += S.RunCell(false, 'TO30', 'F0', 'E', false);
        R += S.RunCell(false, 'TO30', 'F1', '1', false);
        R += S.RunCell(false, 'TO30', 'F1', '2', false);
        R += S.RunCell(false, 'TO30', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:30 f1:30 o30~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:30 f1:30 o30~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:30 f1:30 o30~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:30 o30~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:30 o30~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:30 o30~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o30~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 o30~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure RENHIGH_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'RENHIGH', 'AG', '1', false);
        R += S.RunCell(false, 'RENHIGH', 'AG', '2', false);
        R += S.RunCell(false, 'RENHIGH', 'AG', 'E', false);
        R += S.RunCell(false, 'RENHIGH', 'F0', '1', false);
        R += S.RunCell(false, 'RENHIGH', 'F0', '2', false);
        R += S.RunCell(false, 'RENHIGH', 'F0', 'E', false);
        R += S.RunCell(false, 'RENHIGH', 'F1', '1', false);
        R += S.RunCell(false, 'RENHIGH', 'F1', '2', false);
        R += S.RunCell(false, 'RENHIGH', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:1010 f1:1010 o1010~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:1020 f1:1020 o1020~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:1010 f1:1010 o1010~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:1010 o1010~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:1020 o1020~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:1010 o1010~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o1010~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 o1020~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o1010~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure RENMID_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'RENMID', 'AG', '1', false);
        R += S.RunCell(false, 'RENMID', 'AG', '2', false);
        R += S.RunCell(false, 'RENMID', 'AG', 'E', false);
        R += S.RunCell(false, 'RENMID', 'F0', '1', false);
        R += S.RunCell(false, 'RENMID', 'F0', '2', false);
        R += S.RunCell(false, 'RENMID', 'F0', 'E', false);
        R += S.RunCell(false, 'RENMID', 'F1', '1', false);
        R += S.RunCell(false, 'RENMID', 'F1', '2', false);
        R += S.RunCell(false, 'RENMID', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:25 f1:25 a30 f0:30 f1:30 o30~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:25 f1:25 a30 f0:30 f1:30 o30~10 20 30;;AGE=ERR The record in table XTS WHead already exists. Identification fields and values: Id=''25''~p a10 f0:25 f1:25 a30 ~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:25 a30 f0:30 f1:30 o30~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:25 a30 f0:30 f1:30 o30~10 20 30;;F0E=ERR The record in table XTS WHead already exists. Identification fields and values: Id=''25''~p a10 f0:10 f1:25 a30 f0:30 ~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a30 f0:30 f1:30 o30~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=ERR The record in table XTS WHead already exists. Identification fields and values: Id=''25''~p a10 f0:10 f1:10 a30 f0:30 f1:30 ~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure RESET_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'RESET', 'AG', '1', false);
        R += S.RunCell(false, 'RESET', 'AG', '2', false);
        R += S.RunCell(false, 'RESET', 'AG', 'E', false);
        R += S.RunCell(false, 'RESET', 'F0', '1', false);
        R += S.RunCell(false, 'RESET', 'F0', '2', false);
        R += S.RunCell(false, 'RESET', 'F0', 'E', false);
        R += S.RunCell(false, 'RESET', 'F1', '1', false);
        R += S.RunCell(false, 'RESET', 'F1', '2', false);
        R += S.RunCell(false, 'RESET', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure RESET_View_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'RESET', 'AG', '1', true);
        R += S.RunCell(false, 'RESET', 'AG', '2', true);
        R += S.RunCell(false, 'RESET', 'AG', 'E', true);
        R += S.RunCell(false, 'RESET', 'F0', '1', true);
        R += S.RunCell(false, 'RESET', 'F0', '2', true);
        R += S.RunCell(false, 'RESET', 'F0', 'E', true);
        R += S.RunCell(false, 'RESET', 'F1', '1', true);
        R += S.RunCell(false, 'RESET', 'F1', '2', true);
        R += S.RunCell(false, 'RESET', 'F1', 'E', true);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure KEY_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'KEY', 'AG', '1', false);
        R += S.RunCell(false, 'KEY', 'AG', '2', false);
        R += S.RunCell(false, 'KEY', 'AG', 'E', false);
        R += S.RunCell(false, 'KEY', 'F0', '1', false);
        R += S.RunCell(false, 'KEY', 'F0', '2', false);
        R += S.RunCell(false, 'KEY', 'F0', 'E', false);
        R += S.RunCell(false, 'KEY', 'F1', '1', false);
        R += S.RunCell(false, 'KEY', 'F1', '2', false);
        R += S.RunCell(false, 'KEY', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 a10 f0:10 f1:10 o10~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 a10 f0:10 f1:10 o10~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 a10 f0:10 f1:10 o10~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure DESC_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'DESC', 'AG', '1', false);
        R += S.RunCell(false, 'DESC', 'AG', '2', false);
        R += S.RunCell(false, 'DESC', 'AG', 'E', false);
        R += S.RunCell(false, 'DESC', 'F0', '1', false);
        R += S.RunCell(false, 'DESC', 'F0', '2', false);
        R += S.RunCell(false, 'DESC', 'F0', 'E', false);
        R += S.RunCell(false, 'DESC', 'F1', '1', false);
        R += S.RunCell(false, 'DESC', 'F1', '2', false);
        R += S.RunCell(false, 'DESC', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a10 f0:10 f1:10 o10~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a10 f0:10 f1:10 o10~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 a10 f0:10 f1:10 o10~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure KEYDESC_ExportsMeasuredText()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(false, 'KEYDESC', 'AG', '1', false);
        R += S.RunCell(false, 'KEYDESC', 'AG', '2', false);
        R += S.RunCell(false, 'KEYDESC', 'AG', 'E', false);
        R += S.RunCell(false, 'KEYDESC', 'F0', '1', false);
        R += S.RunCell(false, 'KEYDESC', 'F0', '2', false);
        R += S.RunCell(false, 'KEYDESC', 'F0', 'E', false);
        R += S.RunCell(false, 'KEYDESC', 'F1', '1', false);
        R += S.RunCell(false, 'KEYDESC', 'F1', '2', false);
        R += S.RunCell(false, 'KEYDESC', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;AG2=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 o20~10 20 30;;AGE=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;F01=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;F02=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 o20~10 20 30;;F0E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;F11=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;F12=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a20 f0:20 f1:20 o20~10 20 30;;F1E=ERR Invalid data encountered in stream, unable to read text.~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure NONE_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'NONE', 'AG', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGE=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure NONE_View_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'NONE', 'AG', 'E', true);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AGE=[10,A][20,B]~p a10 f0:10 f1:10 a20 f0:20 f1:20 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure HIGH_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'HIGH', 'AG', '1', false);
        R += S.RunCell(true, 'HIGH', 'AG', '2', false);
        R += S.RunCell(true, 'HIGH', 'AG', 'E', false);
        R += S.RunCell(true, 'HIGH', 'F0', '1', false);
        R += S.RunCell(true, 'HIGH', 'F0', '2', false);
        R += S.RunCell(true, 'HIGH', 'F0', 'E', false);
        R += S.RunCell(true, 'HIGH', 'F1', '1', false);
        R += S.RunCell(true, 'HIGH', 'F1', '2', false);
        R += S.RunCell(true, 'HIGH', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[1010,A]~p a10 f0:1010 f1:1010 o1010~10 20 30;;AG2=[10,A][1020,B]~p a10 f0:10 f1:10 a20 f0:1020 f1:1020 o1020~10 20 30;;AGE=[1010,A]~p a10 f0:1010 f1:1010 o1010~10 20 30;;F01=[1010,A]~p a10 f0:10 f1:1010 o1010~10 20 30;;F02=[10,A][1020,B]~p a10 f0:10 f1:10 a20 f0:20 f1:1020 o1020~10 20 30;;F0E=[1010,A]~p a10 f0:10 f1:1010 o1010~10 20 30;;F11=[10,A]~p a10 f0:10 f1:10 o1010~10 20 30;;F12=[10,A][20,B]~p a10 f0:10 f1:10 a20 f0:20 f1:20 o1020~10 20 30;;F1E=[10,A]~p a10 f0:10 f1:10 o1010~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure ZERO_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'ZERO', 'AG', '1', false);
        R += S.RunCell(true, 'ZERO', 'AG', '2', false);
        R += S.RunCell(true, 'ZERO', 'AG', 'E', false);
        R += S.RunCell(true, 'ZERO', 'F0', '1', false);
        R += S.RunCell(true, 'ZERO', 'F0', '2', false);
        R += S.RunCell(true, 'ZERO', 'F0', 'E', false);
        R += S.RunCell(true, 'ZERO', 'F1', '1', false);
        R += S.RunCell(true, 'ZERO', 'F1', '2', false);
        R += S.RunCell(true, 'ZERO', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[0,A][10,A][20,B][30,C]~p a10 f0:0 f1:0 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AG2=[10,A][0,B][10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:0 f1:0 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AGE=[0,A][0,A][0,A][0,A][0,A][0,A]~p a10 f0:0 f1:0 a10 f0:0 f1:0 a10 f0:0 f1:0 a10 f0:0 f1:0 a10 f0:0 f1:0 a10 f0:0 f1:0 a10 o10~10 20 30;;F01=[0,A][10,A][20,B][30,C]~p a10 f0:10 f1:0 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F02=[10,A][0,B][10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:0 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F0E=[0,A][0,A][0,A][0,A][0,A][0,A]~p a10 f0:10 f1:0 a10 f0:10 f1:0 a10 f0:10 f1:0 a10 f0:10 f1:0 a10 f0:10 f1:0 a10 f0:10 f1:0 a10 o10~10 20 30;;F11=[10,A][10,A][20,B][30,C]~p a10 f0:10 f1:10 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F12=[10,A][20,B][10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=[10,A][10,A][10,A][10,A][10,A][10,A]~p a10 f0:10 f1:10 a10 f0:10 f1:10 a10 f0:10 f1:10 a10 f0:10 f1:10 a10 f0:10 f1:10 a10 f0:10 f1:10 a10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure TO10_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'TO10', 'AG', '1', false);
        R += S.RunCell(true, 'TO10', 'AG', '2', false);
        R += S.RunCell(true, 'TO10', 'AG', 'E', false);
        R += S.RunCell(true, 'TO10', 'F0', '1', false);
        R += S.RunCell(true, 'TO10', 'F0', '2', false);
        R += S.RunCell(true, 'TO10', 'F0', 'E', false);
        R += S.RunCell(true, 'TO10', 'F1', '1', false);
        R += S.RunCell(true, 'TO10', 'F1', '2', false);
        R += S.RunCell(true, 'TO10', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AG2=[10,A][10,B][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AGE=[10,A][10,B][10,B][10,B][10,B][10,B]~p a10 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:10 f1:10 a20 f0:10 f1:10 a20 o20~10 20 30;;F01=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F02=[10,A][10,B][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F0E=[10,A][10,B][10,B][10,B][10,B][10,B]~p a10 f0:10 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:10 a20 f0:20 f1:10 a20 o20~10 20 30;;F11=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F12=[10,A][20,B][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=[10,A][20,B][20,B][20,B][20,B][20,B]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a20 f0:20 f1:20 a20 f0:20 f1:20 a20 f0:20 f1:20 a20 f0:20 f1:20 a20 o20~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure TO30_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'TO30', 'AG', '1', false);
        R += S.RunCell(true, 'TO30', 'AG', '2', false);
        R += S.RunCell(true, 'TO30', 'AG', 'E', false);
        R += S.RunCell(true, 'TO30', 'F0', '1', false);
        R += S.RunCell(true, 'TO30', 'F0', '2', false);
        R += S.RunCell(true, 'TO30', 'F0', 'E', false);
        R += S.RunCell(true, 'TO30', 'F1', '1', false);
        R += S.RunCell(true, 'TO30', 'F1', '2', false);
        R += S.RunCell(true, 'TO30', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[30,A]~p a10 f0:30 f1:30 o30~10 20 30;;AG2=[10,A][30,B]~p a10 f0:10 f1:10 a20 f0:30 f1:30 o30~10 20 30;;AGE=[30,A]~p a10 f0:30 f1:30 o30~10 20 30;;F01=[30,A]~p a10 f0:10 f1:30 o30~10 20 30;;F02=[10,A][30,B]~p a10 f0:10 f1:10 a20 f0:20 f1:30 o30~10 20 30;;F0E=[30,A]~p a10 f0:10 f1:30 o30~10 20 30;;F11=[10,A]~p a10 f0:10 f1:10 o30~10 20 30;;F12=[10,A][20,B]~p a10 f0:10 f1:10 a20 f0:20 f1:20 o30~10 20 30;;F1E=[10,A]~p a10 f0:10 f1:10 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure RENHIGH_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'RENHIGH', 'AG', '1', false);
        R += S.RunCell(true, 'RENHIGH', 'AG', '2', false);
        R += S.RunCell(true, 'RENHIGH', 'AG', 'E', false);
        R += S.RunCell(true, 'RENHIGH', 'F0', '1', false);
        R += S.RunCell(true, 'RENHIGH', 'F0', '2', false);
        R += S.RunCell(true, 'RENHIGH', 'F0', 'E', false);
        R += S.RunCell(true, 'RENHIGH', 'F1', '1', false);
        R += S.RunCell(true, 'RENHIGH', 'F1', '2', false);
        R += S.RunCell(true, 'RENHIGH', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[1010,A]~p a10 f0:1010 f1:1010 o1010~20 30 1010;;AG2=[10,A][1020,B]~p a10 f0:10 f1:10 a20 f0:1020 f1:1020 o1020~10 30 1020;;AGE=[1010,A]~p a10 f0:1010 f1:1010 o1010~20 30 1010;;F01=[1010,A]~p a10 f0:10 f1:1010 o1010~20 30 1010;;F02=[10,A][1020,B]~p a10 f0:10 f1:10 a20 f0:20 f1:1020 o1020~10 30 1020;;F0E=[1010,A]~p a10 f0:10 f1:1010 o1010~20 30 1010;;F11=[10,A]~p a10 f0:10 f1:10 o1010~20 30 1010;;F12=[10,A][20,B]~p a10 f0:10 f1:10 a20 f0:20 f1:20 o1020~10 30 1020;;F1E=[10,A]~p a10 f0:10 f1:10 o1010~20 30 1010;;');
        Observer.Verify();
    end;

    [Test]
    procedure RENMID_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'RENMID', 'AG', '1', false);
        R += S.RunCell(true, 'RENMID', 'AG', '2', false);
        R += S.RunCell(true, 'RENMID', 'AG', 'E', false);
        R += S.RunCell(true, 'RENMID', 'F0', '1', false);
        R += S.RunCell(true, 'RENMID', 'F0', '2', false);
        R += S.RunCell(true, 'RENMID', 'F0', 'E', false);
        R += S.RunCell(true, 'RENMID', 'F1', '1', false);
        R += S.RunCell(true, 'RENMID', 'F1', '2', false);
        R += S.RunCell(true, 'RENMID', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[25,A][30,C]~p a10 f0:25 f1:25 a30 f0:30 f1:30 o30~20 25 30;;AG2=[10,A][25,B][30,C]~p a10 f0:10 f1:10 a20 f0:25 f1:25 a30 f0:30 f1:30 o30~10 25 30;;AGE=ERR The record in table XTS WHead already exists. Identification fields and values: Id=''25''~p a10 f0:25 f1:25 a30 ~10 20 30;;F01=[25,A][30,C]~p a10 f0:10 f1:25 a30 f0:30 f1:30 o30~20 25 30;;F02=[10,A][25,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:25 a30 f0:30 f1:30 o30~10 25 30;;F0E=ERR The record in table XTS WHead already exists. Identification fields and values: Id=''25''~p a10 f0:10 f1:25 a30 f0:30 ~10 20 30;;F11=[10,A][30,C]~p a10 f0:10 f1:10 a30 f0:30 f1:30 o30~20 25 30;;F12=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 25 30;;F1E=ERR The record in table XTS WHead already exists. Identification fields and values: Id=''25''~p a10 f0:10 f1:10 a30 f0:30 f1:30 ~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure RESET_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'RESET', 'AG', '1', false);
        R += S.RunCell(true, 'RESET', 'AG', '2', false);
        R += S.RunCell(true, 'RESET', 'AG', 'E', false);
        R += S.RunCell(true, 'RESET', 'F0', '1', false);
        R += S.RunCell(true, 'RESET', 'F0', '2', false);
        R += S.RunCell(true, 'RESET', 'F0', 'E', false);
        R += S.RunCell(true, 'RESET', 'F1', '1', false);
        R += S.RunCell(true, 'RESET', 'F1', '2', false);
        R += S.RunCell(true, 'RESET', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AG2=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AGE=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F01=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F02=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F0E=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F11=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F12=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure RESET_View_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'RESET', 'AG', '1', true);
        R += S.RunCell(true, 'RESET', 'AG', '2', true);
        R += S.RunCell(true, 'RESET', 'AG', 'E', true);
        R += S.RunCell(true, 'RESET', 'F0', '1', true);
        R += S.RunCell(true, 'RESET', 'F0', '2', true);
        R += S.RunCell(true, 'RESET', 'F0', 'E', true);
        R += S.RunCell(true, 'RESET', 'F1', '1', true);
        R += S.RunCell(true, 'RESET', 'F1', '2', true);
        R += S.RunCell(true, 'RESET', 'F1', 'E', true);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AG2=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;AGE=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F01=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F02=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F0E=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F11=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F12=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;F1E=[10,A][20,B][30,C]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 o30~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure KEY_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'KEY', 'AG', '1', false);
        R += S.RunCell(true, 'KEY', 'AG', '2', false);
        R += S.RunCell(true, 'KEY', 'AG', 'E', false);
        R += S.RunCell(true, 'KEY', 'F0', '1', false);
        R += S.RunCell(true, 'KEY', 'F0', '2', false);
        R += S.RunCell(true, 'KEY', 'F0', 'E', false);
        R += S.RunCell(true, 'KEY', 'F1', '1', false);
        R += S.RunCell(true, 'KEY', 'F1', '2', false);
        R += S.RunCell(true, 'KEY', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;AG2=[10,A][20,B][30,C][10,A]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 a10 f0:10 f1:10 o10~10 20 30;;AGE=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;F01=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;F02=[10,A][20,B][30,C][10,A]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 a10 f0:10 f1:10 o10~10 20 30;;F0E=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;F11=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;F12=[10,A][20,B][30,C][10,A]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a30 f0:30 f1:30 a10 f0:10 f1:10 o10~10 20 30;;F1E=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure DESC_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'DESC', 'AG', '1', false);
        R += S.RunCell(true, 'DESC', 'AG', '2', false);
        R += S.RunCell(true, 'DESC', 'AG', 'E', false);
        R += S.RunCell(true, 'DESC', 'F0', '1', false);
        R += S.RunCell(true, 'DESC', 'F0', '2', false);
        R += S.RunCell(true, 'DESC', 'F0', 'E', false);
        R += S.RunCell(true, 'DESC', 'F1', '1', false);
        R += S.RunCell(true, 'DESC', 'F1', '2', false);
        R += S.RunCell(true, 'DESC', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;AG2=[10,A][20,B][10,A]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a10 f0:10 f1:10 o10~10 20 30;;AGE=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;F01=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;F02=[10,A][20,B][10,A]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a10 f0:10 f1:10 o10~10 20 30;;F0E=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;F11=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;F12=[10,A][20,B][10,A]~p a10 f0:10 f1:10 a20 f0:20 f1:20 a10 f0:10 f1:10 o10~10 20 30;;F1E=[10,A]~p a10 f0:10 f1:10 o10~10 20 30;;');
        Observer.Verify();
    end;

    [Test]
    procedure KEYDESC_ExportsMeasuredXml()
    var
        S: Codeunit "XTSW State";
        Observer: Codeunit "Probe Observer";
        R: Text;
    begin
        R += S.RunCell(true, 'KEYDESC', 'AG', '1', false);
        R += S.RunCell(true, 'KEYDESC', 'AG', '2', false);
        R += S.RunCell(true, 'KEYDESC', 'AG', 'E', false);
        R += S.RunCell(true, 'KEYDESC', 'F0', '1', false);
        R += S.RunCell(true, 'KEYDESC', 'F0', '2', false);
        R += S.RunCell(true, 'KEYDESC', 'F0', 'E', false);
        R += S.RunCell(true, 'KEYDESC', 'F1', '1', false);
        R += S.RunCell(true, 'KEYDESC', 'F1', '2', false);
        R += S.RunCell(true, 'KEYDESC', 'F1', 'E', false);
        Observer.Observe('cells', R);
        Observer.Expect('cells', 'AG1=[10,A][30,C][20,B]~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;AG2=[10,A][20,B]~p a10 f0:10 f1:10 a20 f0:20 f1:20 o20~10 20 30;;AGE=[10,A][30,C][20,B]~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;F01=[10,A][30,C][20,B]~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;F02=[10,A][20,B]~p a10 f0:10 f1:10 a20 f0:20 f1:20 o20~10 20 30;;F0E=[10,A][30,C][20,B]~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;F11=[10,A][30,C][20,B]~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;F12=[10,A][20,B]~p a10 f0:10 f1:10 a20 f0:20 f1:20 o20~10 20 30;;F1E=[10,A][30,C][20,B]~p a10 f0:10 f1:10 a30 f0:30 f1:30 a20 f0:20 f1:20 o20~10 20 30;;');
        Observer.Verify();
    end;
}
