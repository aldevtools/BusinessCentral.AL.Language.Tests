// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of EvalOptionEnumTextObjects.al
// Probe: from al-runner issue 9468 (Evaluate of a text into Option and Enum targets, shapes beyond EvalOptionBlankCaptions.al). Each test reads the texts
//   '', ' ', two blanks, a TAB, 'xyz', member names (also in lower case), captions and ordinals (members, the count, 99 and -1) into the target, once with
//   the result used and once as a statement, each without a format number and with format number 9. Per text it records the return value, the ordinal
//   after the call, Format of the result without and with format 9 (used form), and the error text and code with the ordinal after the call (statement
//   form). The start value is the last member declared in the base enum or option, so a kept value shows.
//   Targets: Evaluate through a FieldRef into some of the Option fields and Enum fields of EvalOptionTextForms.al and EvalEnumFieldTextForms.al.
// Facts: see the Expect lines. BC 27.5, 28.5 and 29.0 gave identical values for every cell, so there is no version guard.
// BC versions: 27+ (tested by the corpus CI matrix)

codeunit 80835 "LT OEM FieldRef Evaluate"
{
    Subtype = Test;

    var
        Row: Record "LT OEM Row" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;

    local procedure Tab(): Text
    var
        T: Text[1];
    begin
        T[1] := 9;
        exit(T);
    end;

    local procedure Show(Ok: Boolean; Ord: Integer; Plain: Text; Xml: Text): Text
    begin
        if Ok then
            exit('ok|' + Format(Ord) + '|' + Plain + '|' + Xml);
        exit('rejected|' + Format(Ord) + '|' + Plain + '|' + Xml);
    end;

    local procedure Start_FO_Cap3()
    begin
        Clear(Row);
        Row.OCap3 := 2;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(11);
    end;

    local procedure U_FO_Cap3(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FO_Cap3();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.OCap3, Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FO_Cap3(Word: Text; Fmt: Integer)
    begin
        Start_FO_Cap3();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FO_Cap3(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FO_Cap3(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.OCap3, Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.OCap3, Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FO_Cap3_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_Cap3('', 0));
        Observer.Observe('space', U_FO_Cap3(' ', 0));
        Observer.Observe('two spaces', U_FO_Cap3('  ', 0));
        Observer.Observe('tab', U_FO_Cap3(Tab(), 0));
        Observer.Observe('xyz', U_FO_Cap3('xyz', 0));
        Observer.Observe('name Alpha', U_FO_Cap3('Alpha', 0));
        Observer.Observe('name Beta', U_FO_Cap3('Beta', 0));
        Observer.Observe('name Gamma', U_FO_Cap3('Gamma', 0));
        Observer.Observe('name lower Alpha', U_FO_Cap3('alpha', 0));
        Observer.Observe('caption Alpha cap', U_FO_Cap3('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_FO_Cap3('Beta cap', 0));
        Observer.Observe('caption Gamma cap', U_FO_Cap3('Gamma cap', 0));
        Observer.Observe('ordinal 0', U_FO_Cap3('0', 0));
        Observer.Observe('ordinal 1', U_FO_Cap3('1', 0));
        Observer.Observe('ordinal 2', U_FO_Cap3('2', 0));
        Observer.Observe('ordinal 3', U_FO_Cap3('3', 0));
        Observer.Observe('ordinal 99', U_FO_Cap3('99', 0));
        Observer.Observe('ordinal -1', U_FO_Cap3('-1', 0));
        Observer.Expect('empty', 'rejected|2|Gamma cap|2');
        Observer.Expect('space', 'rejected|2|Gamma cap|2');
        Observer.Expect('two spaces', 'rejected|2|Gamma cap|2');
        Observer.Expect('tab', 'rejected|2|Gamma cap|2');
        Observer.Expect('xyz', 'rejected|2|Gamma cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma cap|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('caption Gamma cap', 'ok|2|Gamma cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Gamma cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_Cap3_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_Cap3(Observer, 'empty', '', 0);
        S_FO_Cap3(Observer, 'space', ' ', 0);
        S_FO_Cap3(Observer, 'two spaces', '  ', 0);
        S_FO_Cap3(Observer, 'tab', Tab(), 0);
        S_FO_Cap3(Observer, 'xyz', 'xyz', 0);
        S_FO_Cap3(Observer, 'name Alpha', 'Alpha', 0);
        S_FO_Cap3(Observer, 'name Beta', 'Beta', 0);
        S_FO_Cap3(Observer, 'name Gamma', 'Gamma', 0);
        S_FO_Cap3(Observer, 'name lower Alpha', 'alpha', 0);
        S_FO_Cap3(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_FO_Cap3(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_FO_Cap3(Observer, 'caption Gamma cap', 'Gamma cap', 0);
        S_FO_Cap3(Observer, 'ordinal 0', '0', 0);
        S_FO_Cap3(Observer, 'ordinal 1', '1', 0);
        S_FO_Cap3(Observer, 'ordinal 2', '2', 0);
        S_FO_Cap3(Observer, 'ordinal 3', '3', 0);
        S_FO_Cap3(Observer, 'ordinal 99', '99', 0);
        S_FO_Cap3(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma cap|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('caption Gamma cap', 'ok|2|Gamma cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Gamma cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FO_Cap3_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_Cap3('', 9));
        Observer.Observe('space', U_FO_Cap3(' ', 9));
        Observer.Observe('two spaces', U_FO_Cap3('  ', 9));
        Observer.Observe('tab', U_FO_Cap3(Tab(), 9));
        Observer.Observe('xyz', U_FO_Cap3('xyz', 9));
        Observer.Observe('name Alpha', U_FO_Cap3('Alpha', 9));
        Observer.Observe('name Beta', U_FO_Cap3('Beta', 9));
        Observer.Observe('name Gamma', U_FO_Cap3('Gamma', 9));
        Observer.Observe('name lower Alpha', U_FO_Cap3('alpha', 9));
        Observer.Observe('caption Alpha cap', U_FO_Cap3('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_FO_Cap3('Beta cap', 9));
        Observer.Observe('caption Gamma cap', U_FO_Cap3('Gamma cap', 9));
        Observer.Observe('ordinal 0', U_FO_Cap3('0', 9));
        Observer.Observe('ordinal 1', U_FO_Cap3('1', 9));
        Observer.Observe('ordinal 2', U_FO_Cap3('2', 9));
        Observer.Observe('ordinal 3', U_FO_Cap3('3', 9));
        Observer.Observe('ordinal 99', U_FO_Cap3('99', 9));
        Observer.Observe('ordinal -1', U_FO_Cap3('-1', 9));
        Observer.Expect('empty', 'rejected|2|Gamma cap|2');
        Observer.Expect('space', 'rejected|2|Gamma cap|2');
        Observer.Expect('two spaces', 'rejected|2|Gamma cap|2');
        Observer.Expect('tab', 'rejected|2|Gamma cap|2');
        Observer.Expect('xyz', 'rejected|2|Gamma cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma cap|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('caption Gamma cap', 'ok|2|Gamma cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Gamma cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_Cap3_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_Cap3(Observer, 'empty', '', 9);
        S_FO_Cap3(Observer, 'space', ' ', 9);
        S_FO_Cap3(Observer, 'two spaces', '  ', 9);
        S_FO_Cap3(Observer, 'tab', Tab(), 9);
        S_FO_Cap3(Observer, 'xyz', 'xyz', 9);
        S_FO_Cap3(Observer, 'name Alpha', 'Alpha', 9);
        S_FO_Cap3(Observer, 'name Beta', 'Beta', 9);
        S_FO_Cap3(Observer, 'name Gamma', 'Gamma', 9);
        S_FO_Cap3(Observer, 'name lower Alpha', 'alpha', 9);
        S_FO_Cap3(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_FO_Cap3(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_FO_Cap3(Observer, 'caption Gamma cap', 'Gamma cap', 9);
        S_FO_Cap3(Observer, 'ordinal 0', '0', 9);
        S_FO_Cap3(Observer, 'ordinal 1', '1', 9);
        S_FO_Cap3(Observer, 'ordinal 2', '2', 9);
        S_FO_Cap3(Observer, 'ordinal 3', '3', 9);
        S_FO_Cap3(Observer, 'ordinal 99', '99', 9);
        S_FO_Cap3(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Gamma cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma cap|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('caption Gamma cap', 'ok|2|Gamma cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Gamma cap|2');
        Observer.Verify();
    end;




    local procedure Start_FO_Eq2()
    begin
        Clear(Row);
        Row.OEq2 := 1;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(13);
    end;

    local procedure U_FO_Eq2(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FO_Eq2();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.OEq2, Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FO_Eq2(Word: Text; Fmt: Integer)
    begin
        Start_FO_Eq2();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FO_Eq2(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FO_Eq2(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.OEq2, Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.OEq2, Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FO_Eq2_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_Eq2('', 0));
        Observer.Observe('space', U_FO_Eq2(' ', 0));
        Observer.Observe('two spaces', U_FO_Eq2('  ', 0));
        Observer.Observe('tab', U_FO_Eq2(Tab(), 0));
        Observer.Observe('xyz', U_FO_Eq2('xyz', 0));
        Observer.Observe('name Alpha', U_FO_Eq2('Alpha', 0));
        Observer.Observe('name Beta', U_FO_Eq2('Beta', 0));
        Observer.Observe('name lower Alpha', U_FO_Eq2('alpha', 0));
        Observer.Observe('ordinal 0', U_FO_Eq2('0', 0));
        Observer.Observe('ordinal 1', U_FO_Eq2('1', 0));
        Observer.Observe('ordinal 2', U_FO_Eq2('2', 0));
        Observer.Observe('ordinal 99', U_FO_Eq2('99', 0));
        Observer.Observe('ordinal -1', U_FO_Eq2('-1', 0));
        Observer.Expect('empty', 'rejected|1|Beta|1');
        Observer.Expect('space', 'rejected|1|Beta|1');
        Observer.Expect('two spaces', 'rejected|1|Beta|1');
        Observer.Expect('tab', 'rejected|1|Beta|1');
        Observer.Expect('xyz', 'rejected|1|Beta|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_Eq2_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_Eq2(Observer, 'empty', '', 0);
        S_FO_Eq2(Observer, 'space', ' ', 0);
        S_FO_Eq2(Observer, 'two spaces', '  ', 0);
        S_FO_Eq2(Observer, 'tab', Tab(), 0);
        S_FO_Eq2(Observer, 'xyz', 'xyz', 0);
        S_FO_Eq2(Observer, 'name Alpha', 'Alpha', 0);
        S_FO_Eq2(Observer, 'name Beta', 'Beta', 0);
        S_FO_Eq2(Observer, 'name lower Alpha', 'alpha', 0);
        S_FO_Eq2(Observer, 'ordinal 0', '0', 0);
        S_FO_Eq2(Observer, 'ordinal 1', '1', 0);
        S_FO_Eq2(Observer, 'ordinal 2', '2', 0);
        S_FO_Eq2(Observer, 'ordinal 99', '99', 0);
        S_FO_Eq2(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|1|Beta|1');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|1|Beta|1');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|1|Beta|1');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|1|Beta|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FO_Eq2_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_Eq2('', 9));
        Observer.Observe('space', U_FO_Eq2(' ', 9));
        Observer.Observe('two spaces', U_FO_Eq2('  ', 9));
        Observer.Observe('tab', U_FO_Eq2(Tab(), 9));
        Observer.Observe('xyz', U_FO_Eq2('xyz', 9));
        Observer.Observe('name Alpha', U_FO_Eq2('Alpha', 9));
        Observer.Observe('name Beta', U_FO_Eq2('Beta', 9));
        Observer.Observe('name lower Alpha', U_FO_Eq2('alpha', 9));
        Observer.Observe('ordinal 0', U_FO_Eq2('0', 9));
        Observer.Observe('ordinal 1', U_FO_Eq2('1', 9));
        Observer.Observe('ordinal 2', U_FO_Eq2('2', 9));
        Observer.Observe('ordinal 99', U_FO_Eq2('99', 9));
        Observer.Observe('ordinal -1', U_FO_Eq2('-1', 9));
        Observer.Expect('empty', 'rejected|1|Beta|1');
        Observer.Expect('space', 'rejected|1|Beta|1');
        Observer.Expect('two spaces', 'rejected|1|Beta|1');
        Observer.Expect('tab', 'rejected|1|Beta|1');
        Observer.Expect('xyz', 'rejected|1|Beta|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_Eq2_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_Eq2(Observer, 'empty', '', 9);
        S_FO_Eq2(Observer, 'space', ' ', 9);
        S_FO_Eq2(Observer, 'two spaces', '  ', 9);
        S_FO_Eq2(Observer, 'tab', Tab(), 9);
        S_FO_Eq2(Observer, 'xyz', 'xyz', 9);
        S_FO_Eq2(Observer, 'name Alpha', 'Alpha', 9);
        S_FO_Eq2(Observer, 'name Beta', 'Beta', 9);
        S_FO_Eq2(Observer, 'name lower Alpha', 'alpha', 9);
        S_FO_Eq2(Observer, 'ordinal 0', '0', 9);
        S_FO_Eq2(Observer, 'ordinal 1', '1', 9);
        S_FO_Eq2(Observer, 'ordinal 2', '2', 9);
        S_FO_Eq2(Observer, 'ordinal 99', '99', 9);
        S_FO_Eq2(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|1|Beta|1');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|1|Beta|1');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|1|Beta|1');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|1|Beta|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha,Beta');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta|1');
        Observer.Verify();
    end;




    local procedure Start_FO_Reporter()
    begin
        Clear(Row);
        Row.OReporter := 5;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(16);
    end;

    local procedure U_FO_Reporter(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FO_Reporter();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.OReporter, Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FO_Reporter(Word: Text; Fmt: Integer)
    begin
        Start_FO_Reporter();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FO_Reporter(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FO_Reporter(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.OReporter, Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.OReporter, Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FO_Reporter_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_Reporter('', 0));
        Observer.Observe('space', U_FO_Reporter(' ', 0));
        Observer.Observe('two spaces', U_FO_Reporter('  ', 0));
        Observer.Observe('tab', U_FO_Reporter(Tab(), 0));
        Observer.Observe('xyz', U_FO_Reporter('xyz', 0));
        Observer.Observe('name First', U_FO_Reporter('First', 0));
        Observer.Observe('name Second', U_FO_Reporter('Second', 0));
        Observer.Observe('name Third', U_FO_Reporter('Third', 0));
        Observer.Observe('name lower First', U_FO_Reporter('first', 0));
        Observer.Observe('caption First one', U_FO_Reporter('First one', 0));
        Observer.Observe('caption Second one', U_FO_Reporter('Second one', 0));
        Observer.Observe('caption Third one', U_FO_Reporter('Third one', 0));
        Observer.Observe('ordinal 0', U_FO_Reporter('0', 0));
        Observer.Observe('ordinal 1', U_FO_Reporter('1', 0));
        Observer.Observe('ordinal 2', U_FO_Reporter('2', 0));
        Observer.Observe('ordinal 3', U_FO_Reporter('3', 0));
        Observer.Observe('ordinal 4', U_FO_Reporter('4', 0));
        Observer.Observe('ordinal 5', U_FO_Reporter('5', 0));
        Observer.Observe('ordinal 6', U_FO_Reporter('6', 0));
        Observer.Observe('ordinal 99', U_FO_Reporter('99', 0));
        Observer.Observe('ordinal -1', U_FO_Reporter('-1', 0));
        Observer.Expect('empty', 'rejected|5|Skip it|5');
        Observer.Expect('space', 'rejected|5|Skip it|5');
        Observer.Expect('two spaces', 'rejected|5|Skip it|5');
        Observer.Expect('tab', 'rejected|5|Skip it|5');
        Observer.Expect('xyz', 'rejected|5|Skip it|5');
        Observer.Expect('name First', 'ok|0|First one|0');
        Observer.Expect('name Second', 'ok|1|Second one|1');
        Observer.Expect('name Third', 'ok|2|Third one|2');
        Observer.Expect('name lower First', 'ok|0|First one|0');
        Observer.Expect('caption First one', 'ok|0|First one|0');
        Observer.Expect('caption Second one', 'ok|1|Second one|1');
        Observer.Expect('caption Third one', 'ok|2|Third one|2');
        Observer.Expect('ordinal 0', 'ok|0|First one|0');
        Observer.Expect('ordinal 1', 'ok|1|Second one|1');
        Observer.Expect('ordinal 2', 'ok|2|Third one|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 5', 'ok|5|Skip it|5');
        Observer.Expect('ordinal 6', 'ok|6|6|6');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|5|Skip it|5');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_Reporter_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_Reporter(Observer, 'empty', '', 0);
        S_FO_Reporter(Observer, 'space', ' ', 0);
        S_FO_Reporter(Observer, 'two spaces', '  ', 0);
        S_FO_Reporter(Observer, 'tab', Tab(), 0);
        S_FO_Reporter(Observer, 'xyz', 'xyz', 0);
        S_FO_Reporter(Observer, 'name First', 'First', 0);
        S_FO_Reporter(Observer, 'name Second', 'Second', 0);
        S_FO_Reporter(Observer, 'name Third', 'Third', 0);
        S_FO_Reporter(Observer, 'name lower First', 'first', 0);
        S_FO_Reporter(Observer, 'caption First one', 'First one', 0);
        S_FO_Reporter(Observer, 'caption Second one', 'Second one', 0);
        S_FO_Reporter(Observer, 'caption Third one', 'Third one', 0);
        S_FO_Reporter(Observer, 'ordinal 0', '0', 0);
        S_FO_Reporter(Observer, 'ordinal 1', '1', 0);
        S_FO_Reporter(Observer, 'ordinal 2', '2', 0);
        S_FO_Reporter(Observer, 'ordinal 3', '3', 0);
        S_FO_Reporter(Observer, 'ordinal 4', '4', 0);
        S_FO_Reporter(Observer, 'ordinal 5', '5', 0);
        S_FO_Reporter(Observer, 'ordinal 6', '6', 0);
        S_FO_Reporter(Observer, 'ordinal 99', '99', 0);
        S_FO_Reporter(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|5|Skip it|5');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|5|Skip it|5');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|5|Skip it|5');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|5|Skip it|5');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|5|Skip it|5');
        Observer.Expect('name First', 'ok|0|First one|0');
        Observer.Expect('name Second', 'ok|1|Second one|1');
        Observer.Expect('name Third', 'ok|2|Third one|2');
        Observer.Expect('name lower First', 'ok|0|First one|0');
        Observer.Expect('caption First one', 'ok|0|First one|0');
        Observer.Expect('caption Second one', 'ok|1|Second one|1');
        Observer.Expect('caption Third one', 'ok|2|Third one|2');
        Observer.Expect('ordinal 0', 'ok|0|First one|0');
        Observer.Expect('ordinal 1', 'ok|1|Second one|1');
        Observer.Expect('ordinal 2', 'ok|2|Third one|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 5', 'ok|5|Skip it|5');
        Observer.Expect('ordinal 6', 'ok|6|6|6');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|5|Skip it|5');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FO_Reporter_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_Reporter('', 9));
        Observer.Observe('space', U_FO_Reporter(' ', 9));
        Observer.Observe('two spaces', U_FO_Reporter('  ', 9));
        Observer.Observe('tab', U_FO_Reporter(Tab(), 9));
        Observer.Observe('xyz', U_FO_Reporter('xyz', 9));
        Observer.Observe('name First', U_FO_Reporter('First', 9));
        Observer.Observe('name Second', U_FO_Reporter('Second', 9));
        Observer.Observe('name Third', U_FO_Reporter('Third', 9));
        Observer.Observe('name lower First', U_FO_Reporter('first', 9));
        Observer.Observe('caption First one', U_FO_Reporter('First one', 9));
        Observer.Observe('caption Second one', U_FO_Reporter('Second one', 9));
        Observer.Observe('caption Third one', U_FO_Reporter('Third one', 9));
        Observer.Observe('ordinal 0', U_FO_Reporter('0', 9));
        Observer.Observe('ordinal 1', U_FO_Reporter('1', 9));
        Observer.Observe('ordinal 2', U_FO_Reporter('2', 9));
        Observer.Observe('ordinal 3', U_FO_Reporter('3', 9));
        Observer.Observe('ordinal 4', U_FO_Reporter('4', 9));
        Observer.Observe('ordinal 5', U_FO_Reporter('5', 9));
        Observer.Observe('ordinal 6', U_FO_Reporter('6', 9));
        Observer.Observe('ordinal 99', U_FO_Reporter('99', 9));
        Observer.Observe('ordinal -1', U_FO_Reporter('-1', 9));
        Observer.Expect('empty', 'rejected|5|Skip it|5');
        Observer.Expect('space', 'rejected|5|Skip it|5');
        Observer.Expect('two spaces', 'rejected|5|Skip it|5');
        Observer.Expect('tab', 'rejected|5|Skip it|5');
        Observer.Expect('xyz', 'rejected|5|Skip it|5');
        Observer.Expect('name First', 'ok|0|First one|0');
        Observer.Expect('name Second', 'ok|1|Second one|1');
        Observer.Expect('name Third', 'ok|2|Third one|2');
        Observer.Expect('name lower First', 'ok|0|First one|0');
        Observer.Expect('caption First one', 'ok|0|First one|0');
        Observer.Expect('caption Second one', 'ok|1|Second one|1');
        Observer.Expect('caption Third one', 'ok|2|Third one|2');
        Observer.Expect('ordinal 0', 'ok|0|First one|0');
        Observer.Expect('ordinal 1', 'ok|1|Second one|1');
        Observer.Expect('ordinal 2', 'ok|2|Third one|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 5', 'ok|5|Skip it|5');
        Observer.Expect('ordinal 6', 'ok|6|6|6');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|5|Skip it|5');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_Reporter_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_Reporter(Observer, 'empty', '', 9);
        S_FO_Reporter(Observer, 'space', ' ', 9);
        S_FO_Reporter(Observer, 'two spaces', '  ', 9);
        S_FO_Reporter(Observer, 'tab', Tab(), 9);
        S_FO_Reporter(Observer, 'xyz', 'xyz', 9);
        S_FO_Reporter(Observer, 'name First', 'First', 9);
        S_FO_Reporter(Observer, 'name Second', 'Second', 9);
        S_FO_Reporter(Observer, 'name Third', 'Third', 9);
        S_FO_Reporter(Observer, 'name lower First', 'first', 9);
        S_FO_Reporter(Observer, 'caption First one', 'First one', 9);
        S_FO_Reporter(Observer, 'caption Second one', 'Second one', 9);
        S_FO_Reporter(Observer, 'caption Third one', 'Third one', 9);
        S_FO_Reporter(Observer, 'ordinal 0', '0', 9);
        S_FO_Reporter(Observer, 'ordinal 1', '1', 9);
        S_FO_Reporter(Observer, 'ordinal 2', '2', 9);
        S_FO_Reporter(Observer, 'ordinal 3', '3', 9);
        S_FO_Reporter(Observer, 'ordinal 4', '4', 9);
        S_FO_Reporter(Observer, 'ordinal 5', '5', 9);
        S_FO_Reporter(Observer, 'ordinal 6', '6', 9);
        S_FO_Reporter(Observer, 'ordinal 99', '99', 9);
        S_FO_Reporter(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|5|Skip it|5');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|5|Skip it|5');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|5|Skip it|5');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|5|Skip it|5');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|5|Skip it|5');
        Observer.Expect('name First', 'ok|0|First one|0');
        Observer.Expect('name Second', 'ok|1|Second one|1');
        Observer.Expect('name Third', 'ok|2|Third one|2');
        Observer.Expect('name lower First', 'ok|0|First one|0');
        Observer.Expect('caption First one', 'ok|0|First one|0');
        Observer.Expect('caption Second one', 'ok|1|Second one|1');
        Observer.Expect('caption Third one', 'ok|2|Third one|2');
        Observer.Expect('ordinal 0', 'ok|0|First one|0');
        Observer.Expect('ordinal 1', 'ok|1|Second one|1');
        Observer.Expect('ordinal 2', 'ok|2|Third one|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 5', 'ok|5|Skip it|5');
        Observer.Expect('ordinal 6', 'ok|6|6|6');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: First one,Second one,Third one,,,Skip it');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|5|Skip it|5');
        Observer.Verify();
    end;




    local procedure Start_FO_FirstEmpty()
    begin
        Clear(Row);
        Row.OFirstEmpty := 2;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(18);
    end;

    local procedure U_FO_FirstEmpty(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FO_FirstEmpty();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.OFirstEmpty, Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FO_FirstEmpty(Word: Text; Fmt: Integer)
    begin
        Start_FO_FirstEmpty();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FO_FirstEmpty(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FO_FirstEmpty(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.OFirstEmpty, Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.OFirstEmpty, Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FO_FirstEmpty_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_FirstEmpty('', 0));
        Observer.Observe('space', U_FO_FirstEmpty(' ', 0));
        Observer.Observe('two spaces', U_FO_FirstEmpty('  ', 0));
        Observer.Observe('tab', U_FO_FirstEmpty(Tab(), 0));
        Observer.Observe('xyz', U_FO_FirstEmpty('xyz', 0));
        Observer.Observe('name A', U_FO_FirstEmpty('A', 0));
        Observer.Observe('name B', U_FO_FirstEmpty('B', 0));
        Observer.Observe('name lower A', U_FO_FirstEmpty('a', 0));
        Observer.Observe('caption A cap', U_FO_FirstEmpty('A cap', 0));
        Observer.Observe('caption B cap', U_FO_FirstEmpty('B cap', 0));
        Observer.Observe('ordinal 0', U_FO_FirstEmpty('0', 0));
        Observer.Observe('ordinal 1', U_FO_FirstEmpty('1', 0));
        Observer.Observe('ordinal 2', U_FO_FirstEmpty('2', 0));
        Observer.Observe('ordinal 3', U_FO_FirstEmpty('3', 0));
        Observer.Observe('ordinal 99', U_FO_FirstEmpty('99', 0));
        Observer.Observe('ordinal -1', U_FO_FirstEmpty('-1', 0));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_FirstEmpty_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_FirstEmpty(Observer, 'empty', '', 0);
        S_FO_FirstEmpty(Observer, 'space', ' ', 0);
        S_FO_FirstEmpty(Observer, 'two spaces', '  ', 0);
        S_FO_FirstEmpty(Observer, 'tab', Tab(), 0);
        S_FO_FirstEmpty(Observer, 'xyz', 'xyz', 0);
        S_FO_FirstEmpty(Observer, 'name A', 'A', 0);
        S_FO_FirstEmpty(Observer, 'name B', 'B', 0);
        S_FO_FirstEmpty(Observer, 'name lower A', 'a', 0);
        S_FO_FirstEmpty(Observer, 'caption A cap', 'A cap', 0);
        S_FO_FirstEmpty(Observer, 'caption B cap', 'B cap', 0);
        S_FO_FirstEmpty(Observer, 'ordinal 0', '0', 0);
        S_FO_FirstEmpty(Observer, 'ordinal 1', '1', 0);
        S_FO_FirstEmpty(Observer, 'ordinal 2', '2', 0);
        S_FO_FirstEmpty(Observer, 'ordinal 3', '3', 0);
        S_FO_FirstEmpty(Observer, 'ordinal 99', '99', 0);
        S_FO_FirstEmpty(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FO_FirstEmpty_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_FirstEmpty('', 9));
        Observer.Observe('space', U_FO_FirstEmpty(' ', 9));
        Observer.Observe('two spaces', U_FO_FirstEmpty('  ', 9));
        Observer.Observe('tab', U_FO_FirstEmpty(Tab(), 9));
        Observer.Observe('xyz', U_FO_FirstEmpty('xyz', 9));
        Observer.Observe('name A', U_FO_FirstEmpty('A', 9));
        Observer.Observe('name B', U_FO_FirstEmpty('B', 9));
        Observer.Observe('name lower A', U_FO_FirstEmpty('a', 9));
        Observer.Observe('caption A cap', U_FO_FirstEmpty('A cap', 9));
        Observer.Observe('caption B cap', U_FO_FirstEmpty('B cap', 9));
        Observer.Observe('ordinal 0', U_FO_FirstEmpty('0', 9));
        Observer.Observe('ordinal 1', U_FO_FirstEmpty('1', 9));
        Observer.Observe('ordinal 2', U_FO_FirstEmpty('2', 9));
        Observer.Observe('ordinal 3', U_FO_FirstEmpty('3', 9));
        Observer.Observe('ordinal 99', U_FO_FirstEmpty('99', 9));
        Observer.Observe('ordinal -1', U_FO_FirstEmpty('-1', 9));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_FirstEmpty_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_FirstEmpty(Observer, 'empty', '', 9);
        S_FO_FirstEmpty(Observer, 'space', ' ', 9);
        S_FO_FirstEmpty(Observer, 'two spaces', '  ', 9);
        S_FO_FirstEmpty(Observer, 'tab', Tab(), 9);
        S_FO_FirstEmpty(Observer, 'xyz', 'xyz', 9);
        S_FO_FirstEmpty(Observer, 'name A', 'A', 9);
        S_FO_FirstEmpty(Observer, 'name B', 'B', 9);
        S_FO_FirstEmpty(Observer, 'name lower A', 'a', 9);
        S_FO_FirstEmpty(Observer, 'caption A cap', 'A cap', 9);
        S_FO_FirstEmpty(Observer, 'caption B cap', 'B cap', 9);
        S_FO_FirstEmpty(Observer, 'ordinal 0', '0', 9);
        S_FO_FirstEmpty(Observer, 'ordinal 1', '1', 9);
        S_FO_FirstEmpty(Observer, 'ordinal 2', '2', 9);
        S_FO_FirstEmpty(Observer, 'ordinal 3', '3', 9);
        S_FO_FirstEmpty(Observer, 'ordinal 99', '99', 9);
        S_FO_FirstEmpty(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: ,A cap,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    local procedure Start_FO_SpaceEmptyCap()
    begin
        Clear(Row);
        Row.OSpaceEmptyCap := 2;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(20);
    end;

    local procedure U_FO_SpaceEmptyCap(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FO_SpaceEmptyCap();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.OSpaceEmptyCap, Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FO_SpaceEmptyCap(Word: Text; Fmt: Integer)
    begin
        Start_FO_SpaceEmptyCap();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FO_SpaceEmptyCap(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FO_SpaceEmptyCap(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.OSpaceEmptyCap, Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.OSpaceEmptyCap, Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FO_SpaceEmptyCap_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_SpaceEmptyCap('', 0));
        Observer.Observe('space', U_FO_SpaceEmptyCap(' ', 0));
        Observer.Observe('two spaces', U_FO_SpaceEmptyCap('  ', 0));
        Observer.Observe('tab', U_FO_SpaceEmptyCap(Tab(), 0));
        Observer.Observe('xyz', U_FO_SpaceEmptyCap('xyz', 0));
        Observer.Observe('name A', U_FO_SpaceEmptyCap('A', 0));
        Observer.Observe('name B', U_FO_SpaceEmptyCap('B', 0));
        Observer.Observe('name lower A', U_FO_SpaceEmptyCap('a', 0));
        Observer.Observe('caption A cap', U_FO_SpaceEmptyCap('A cap', 0));
        Observer.Observe('caption B cap', U_FO_SpaceEmptyCap('B cap', 0));
        Observer.Observe('ordinal 0', U_FO_SpaceEmptyCap('0', 0));
        Observer.Observe('ordinal 1', U_FO_SpaceEmptyCap('1', 0));
        Observer.Observe('ordinal 2', U_FO_SpaceEmptyCap('2', 0));
        Observer.Observe('ordinal 3', U_FO_SpaceEmptyCap('3', 0));
        Observer.Observe('ordinal 99', U_FO_SpaceEmptyCap('99', 0));
        Observer.Observe('ordinal -1', U_FO_SpaceEmptyCap('-1', 0));
        Observer.Expect('empty', 'ok|0| |0');
        Observer.Expect('space', 'ok|0| |0');
        Observer.Expect('two spaces', 'ok|0| |0');
        Observer.Expect('tab', 'ok|0| |0');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0| |0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_SpaceEmptyCap_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_SpaceEmptyCap(Observer, 'empty', '', 0);
        S_FO_SpaceEmptyCap(Observer, 'space', ' ', 0);
        S_FO_SpaceEmptyCap(Observer, 'two spaces', '  ', 0);
        S_FO_SpaceEmptyCap(Observer, 'tab', Tab(), 0);
        S_FO_SpaceEmptyCap(Observer, 'xyz', 'xyz', 0);
        S_FO_SpaceEmptyCap(Observer, 'name A', 'A', 0);
        S_FO_SpaceEmptyCap(Observer, 'name B', 'B', 0);
        S_FO_SpaceEmptyCap(Observer, 'name lower A', 'a', 0);
        S_FO_SpaceEmptyCap(Observer, 'caption A cap', 'A cap', 0);
        S_FO_SpaceEmptyCap(Observer, 'caption B cap', 'B cap', 0);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 0', '0', 0);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 1', '1', 0);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 2', '2', 0);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 3', '3', 0);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 99', '99', 0);
        S_FO_SpaceEmptyCap(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|0| |0');
        Observer.Expect('space', 'ok|0| |0');
        Observer.Expect('two spaces', 'ok|0| |0');
        Observer.Expect('tab', 'ok|0| |0');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are:  ,A cap,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0| |0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are:  ,A cap,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FO_SpaceEmptyCap_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_SpaceEmptyCap('', 9));
        Observer.Observe('space', U_FO_SpaceEmptyCap(' ', 9));
        Observer.Observe('two spaces', U_FO_SpaceEmptyCap('  ', 9));
        Observer.Observe('tab', U_FO_SpaceEmptyCap(Tab(), 9));
        Observer.Observe('xyz', U_FO_SpaceEmptyCap('xyz', 9));
        Observer.Observe('name A', U_FO_SpaceEmptyCap('A', 9));
        Observer.Observe('name B', U_FO_SpaceEmptyCap('B', 9));
        Observer.Observe('name lower A', U_FO_SpaceEmptyCap('a', 9));
        Observer.Observe('caption A cap', U_FO_SpaceEmptyCap('A cap', 9));
        Observer.Observe('caption B cap', U_FO_SpaceEmptyCap('B cap', 9));
        Observer.Observe('ordinal 0', U_FO_SpaceEmptyCap('0', 9));
        Observer.Observe('ordinal 1', U_FO_SpaceEmptyCap('1', 9));
        Observer.Observe('ordinal 2', U_FO_SpaceEmptyCap('2', 9));
        Observer.Observe('ordinal 3', U_FO_SpaceEmptyCap('3', 9));
        Observer.Observe('ordinal 99', U_FO_SpaceEmptyCap('99', 9));
        Observer.Observe('ordinal -1', U_FO_SpaceEmptyCap('-1', 9));
        Observer.Expect('empty', 'ok|0| |0');
        Observer.Expect('space', 'ok|0| |0');
        Observer.Expect('two spaces', 'ok|0| |0');
        Observer.Expect('tab', 'ok|0| |0');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0| |0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_SpaceEmptyCap_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_SpaceEmptyCap(Observer, 'empty', '', 9);
        S_FO_SpaceEmptyCap(Observer, 'space', ' ', 9);
        S_FO_SpaceEmptyCap(Observer, 'two spaces', '  ', 9);
        S_FO_SpaceEmptyCap(Observer, 'tab', Tab(), 9);
        S_FO_SpaceEmptyCap(Observer, 'xyz', 'xyz', 9);
        S_FO_SpaceEmptyCap(Observer, 'name A', 'A', 9);
        S_FO_SpaceEmptyCap(Observer, 'name B', 'B', 9);
        S_FO_SpaceEmptyCap(Observer, 'name lower A', 'a', 9);
        S_FO_SpaceEmptyCap(Observer, 'caption A cap', 'A cap', 9);
        S_FO_SpaceEmptyCap(Observer, 'caption B cap', 'B cap', 9);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 0', '0', 9);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 1', '1', 9);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 2', '2', 9);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 3', '3', 9);
        S_FO_SpaceEmptyCap(Observer, 'ordinal 99', '99', 9);
        S_FO_SpaceEmptyCap(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|0| |0');
        Observer.Expect('space', 'ok|0| |0');
        Observer.Expect('two spaces', 'ok|0| |0');
        Observer.Expect('tab', 'ok|0| |0');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are:  ,A cap,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0| |0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are:  ,A cap,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    local procedure Start_FO_NamedEmptyCap()
    begin
        Clear(Row);
        Row.ONamedEmptyCap := 2;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(21);
    end;

    local procedure U_FO_NamedEmptyCap(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FO_NamedEmptyCap();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.ONamedEmptyCap, Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FO_NamedEmptyCap(Word: Text; Fmt: Integer)
    begin
        Start_FO_NamedEmptyCap();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FO_NamedEmptyCap(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FO_NamedEmptyCap(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.ONamedEmptyCap, Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.ONamedEmptyCap, Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FO_NamedEmptyCap_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_NamedEmptyCap('', 0));
        Observer.Observe('space', U_FO_NamedEmptyCap(' ', 0));
        Observer.Observe('two spaces', U_FO_NamedEmptyCap('  ', 0));
        Observer.Observe('tab', U_FO_NamedEmptyCap(Tab(), 0));
        Observer.Observe('xyz', U_FO_NamedEmptyCap('xyz', 0));
        Observer.Observe('name None', U_FO_NamedEmptyCap('None', 0));
        Observer.Observe('name A', U_FO_NamedEmptyCap('A', 0));
        Observer.Observe('name B', U_FO_NamedEmptyCap('B', 0));
        Observer.Observe('name lower None', U_FO_NamedEmptyCap('none', 0));
        Observer.Observe('caption A cap', U_FO_NamedEmptyCap('A cap', 0));
        Observer.Observe('caption B cap', U_FO_NamedEmptyCap('B cap', 0));
        Observer.Observe('ordinal 0', U_FO_NamedEmptyCap('0', 0));
        Observer.Observe('ordinal 1', U_FO_NamedEmptyCap('1', 0));
        Observer.Observe('ordinal 2', U_FO_NamedEmptyCap('2', 0));
        Observer.Observe('ordinal 3', U_FO_NamedEmptyCap('3', 0));
        Observer.Observe('ordinal 99', U_FO_NamedEmptyCap('99', 0));
        Observer.Observe('ordinal -1', U_FO_NamedEmptyCap('-1', 0));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|0|None|0');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|0|None|0');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|None|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_NamedEmptyCap_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_NamedEmptyCap(Observer, 'empty', '', 0);
        S_FO_NamedEmptyCap(Observer, 'space', ' ', 0);
        S_FO_NamedEmptyCap(Observer, 'two spaces', '  ', 0);
        S_FO_NamedEmptyCap(Observer, 'tab', Tab(), 0);
        S_FO_NamedEmptyCap(Observer, 'xyz', 'xyz', 0);
        S_FO_NamedEmptyCap(Observer, 'name None', 'None', 0);
        S_FO_NamedEmptyCap(Observer, 'name A', 'A', 0);
        S_FO_NamedEmptyCap(Observer, 'name B', 'B', 0);
        S_FO_NamedEmptyCap(Observer, 'name lower None', 'none', 0);
        S_FO_NamedEmptyCap(Observer, 'caption A cap', 'A cap', 0);
        S_FO_NamedEmptyCap(Observer, 'caption B cap', 'B cap', 0);
        S_FO_NamedEmptyCap(Observer, 'ordinal 0', '0', 0);
        S_FO_NamedEmptyCap(Observer, 'ordinal 1', '1', 0);
        S_FO_NamedEmptyCap(Observer, 'ordinal 2', '2', 0);
        S_FO_NamedEmptyCap(Observer, 'ordinal 3', '3', 0);
        S_FO_NamedEmptyCap(Observer, 'ordinal 99', '99', 0);
        S_FO_NamedEmptyCap(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|0|None|0');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|0|None|0');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|None|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FO_NamedEmptyCap_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_NamedEmptyCap('', 9));
        Observer.Observe('space', U_FO_NamedEmptyCap(' ', 9));
        Observer.Observe('two spaces', U_FO_NamedEmptyCap('  ', 9));
        Observer.Observe('tab', U_FO_NamedEmptyCap(Tab(), 9));
        Observer.Observe('xyz', U_FO_NamedEmptyCap('xyz', 9));
        Observer.Observe('name None', U_FO_NamedEmptyCap('None', 9));
        Observer.Observe('name A', U_FO_NamedEmptyCap('A', 9));
        Observer.Observe('name B', U_FO_NamedEmptyCap('B', 9));
        Observer.Observe('name lower None', U_FO_NamedEmptyCap('none', 9));
        Observer.Observe('caption A cap', U_FO_NamedEmptyCap('A cap', 9));
        Observer.Observe('caption B cap', U_FO_NamedEmptyCap('B cap', 9));
        Observer.Observe('ordinal 0', U_FO_NamedEmptyCap('0', 9));
        Observer.Observe('ordinal 1', U_FO_NamedEmptyCap('1', 9));
        Observer.Observe('ordinal 2', U_FO_NamedEmptyCap('2', 9));
        Observer.Observe('ordinal 3', U_FO_NamedEmptyCap('3', 9));
        Observer.Observe('ordinal 99', U_FO_NamedEmptyCap('99', 9));
        Observer.Observe('ordinal -1', U_FO_NamedEmptyCap('-1', 9));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|0|None|0');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|0|None|0');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|None|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_NamedEmptyCap_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_NamedEmptyCap(Observer, 'empty', '', 9);
        S_FO_NamedEmptyCap(Observer, 'space', ' ', 9);
        S_FO_NamedEmptyCap(Observer, 'two spaces', '  ', 9);
        S_FO_NamedEmptyCap(Observer, 'tab', Tab(), 9);
        S_FO_NamedEmptyCap(Observer, 'xyz', 'xyz', 9);
        S_FO_NamedEmptyCap(Observer, 'name None', 'None', 9);
        S_FO_NamedEmptyCap(Observer, 'name A', 'A', 9);
        S_FO_NamedEmptyCap(Observer, 'name B', 'B', 9);
        S_FO_NamedEmptyCap(Observer, 'name lower None', 'none', 9);
        S_FO_NamedEmptyCap(Observer, 'caption A cap', 'A cap', 9);
        S_FO_NamedEmptyCap(Observer, 'caption B cap', 'B cap', 9);
        S_FO_NamedEmptyCap(Observer, 'ordinal 0', '0', 9);
        S_FO_NamedEmptyCap(Observer, 'ordinal 1', '1', 9);
        S_FO_NamedEmptyCap(Observer, 'ordinal 2', '2', 9);
        S_FO_NamedEmptyCap(Observer, 'ordinal 3', '3', 9);
        S_FO_NamedEmptyCap(Observer, 'ordinal 99', '99', 9);
        S_FO_NamedEmptyCap(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|0|None|0');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|0|None|0');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|None|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: None,A cap,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    local procedure Start_FO_EmptySpaceCapMid()
    begin
        Clear(Row);
        Row.OEmptySpaceCapMid := 2;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(23);
    end;

    local procedure U_FO_EmptySpaceCapMid(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FO_EmptySpaceCapMid();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.OEmptySpaceCapMid, Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FO_EmptySpaceCapMid(Word: Text; Fmt: Integer)
    begin
        Start_FO_EmptySpaceCapMid();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FO_EmptySpaceCapMid(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FO_EmptySpaceCapMid(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.OEmptySpaceCapMid, Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.OEmptySpaceCapMid, Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FO_EmptySpaceCapMid_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_EmptySpaceCapMid('', 0));
        Observer.Observe('space', U_FO_EmptySpaceCapMid(' ', 0));
        Observer.Observe('two spaces', U_FO_EmptySpaceCapMid('  ', 0));
        Observer.Observe('tab', U_FO_EmptySpaceCapMid(Tab(), 0));
        Observer.Observe('xyz', U_FO_EmptySpaceCapMid('xyz', 0));
        Observer.Observe('name A', U_FO_EmptySpaceCapMid('A', 0));
        Observer.Observe('name B', U_FO_EmptySpaceCapMid('B', 0));
        Observer.Observe('name lower A', U_FO_EmptySpaceCapMid('a', 0));
        Observer.Observe('caption A cap', U_FO_EmptySpaceCapMid('A cap', 0));
        Observer.Observe('caption B cap', U_FO_EmptySpaceCapMid('B cap', 0));
        Observer.Observe('ordinal 0', U_FO_EmptySpaceCapMid('0', 0));
        Observer.Observe('ordinal 1', U_FO_EmptySpaceCapMid('1', 0));
        Observer.Observe('ordinal 2', U_FO_EmptySpaceCapMid('2', 0));
        Observer.Observe('ordinal 3', U_FO_EmptySpaceCapMid('3', 0));
        Observer.Observe('ordinal 99', U_FO_EmptySpaceCapMid('99', 0));
        Observer.Observe('ordinal -1', U_FO_EmptySpaceCapMid('-1', 0));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|0|A cap|0');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|0|A cap|0');
        Observer.Expect('caption A cap', 'ok|0|A cap|0');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|A cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_EmptySpaceCapMid_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_EmptySpaceCapMid(Observer, 'empty', '', 0);
        S_FO_EmptySpaceCapMid(Observer, 'space', ' ', 0);
        S_FO_EmptySpaceCapMid(Observer, 'two spaces', '  ', 0);
        S_FO_EmptySpaceCapMid(Observer, 'tab', Tab(), 0);
        S_FO_EmptySpaceCapMid(Observer, 'xyz', 'xyz', 0);
        S_FO_EmptySpaceCapMid(Observer, 'name A', 'A', 0);
        S_FO_EmptySpaceCapMid(Observer, 'name B', 'B', 0);
        S_FO_EmptySpaceCapMid(Observer, 'name lower A', 'a', 0);
        S_FO_EmptySpaceCapMid(Observer, 'caption A cap', 'A cap', 0);
        S_FO_EmptySpaceCapMid(Observer, 'caption B cap', 'B cap', 0);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 0', '0', 0);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 1', '1', 0);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 2', '2', 0);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 3', '3', 0);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 99', '99', 0);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: A cap, ,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|0|A cap|0');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|0|A cap|0');
        Observer.Expect('caption A cap', 'ok|0|A cap|0');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|A cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: A cap, ,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FO_EmptySpaceCapMid_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FO_EmptySpaceCapMid('', 9));
        Observer.Observe('space', U_FO_EmptySpaceCapMid(' ', 9));
        Observer.Observe('two spaces', U_FO_EmptySpaceCapMid('  ', 9));
        Observer.Observe('tab', U_FO_EmptySpaceCapMid(Tab(), 9));
        Observer.Observe('xyz', U_FO_EmptySpaceCapMid('xyz', 9));
        Observer.Observe('name A', U_FO_EmptySpaceCapMid('A', 9));
        Observer.Observe('name B', U_FO_EmptySpaceCapMid('B', 9));
        Observer.Observe('name lower A', U_FO_EmptySpaceCapMid('a', 9));
        Observer.Observe('caption A cap', U_FO_EmptySpaceCapMid('A cap', 9));
        Observer.Observe('caption B cap', U_FO_EmptySpaceCapMid('B cap', 9));
        Observer.Observe('ordinal 0', U_FO_EmptySpaceCapMid('0', 9));
        Observer.Observe('ordinal 1', U_FO_EmptySpaceCapMid('1', 9));
        Observer.Observe('ordinal 2', U_FO_EmptySpaceCapMid('2', 9));
        Observer.Observe('ordinal 3', U_FO_EmptySpaceCapMid('3', 9));
        Observer.Observe('ordinal 99', U_FO_EmptySpaceCapMid('99', 9));
        Observer.Observe('ordinal -1', U_FO_EmptySpaceCapMid('-1', 9));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|0|A cap|0');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|0|A cap|0');
        Observer.Expect('caption A cap', 'ok|0|A cap|0');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|A cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FO_EmptySpaceCapMid_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FO_EmptySpaceCapMid(Observer, 'empty', '', 9);
        S_FO_EmptySpaceCapMid(Observer, 'space', ' ', 9);
        S_FO_EmptySpaceCapMid(Observer, 'two spaces', '  ', 9);
        S_FO_EmptySpaceCapMid(Observer, 'tab', Tab(), 9);
        S_FO_EmptySpaceCapMid(Observer, 'xyz', 'xyz', 9);
        S_FO_EmptySpaceCapMid(Observer, 'name A', 'A', 9);
        S_FO_EmptySpaceCapMid(Observer, 'name B', 'B', 9);
        S_FO_EmptySpaceCapMid(Observer, 'name lower A', 'a', 9);
        S_FO_EmptySpaceCapMid(Observer, 'caption A cap', 'A cap', 9);
        S_FO_EmptySpaceCapMid(Observer, 'caption B cap', 'B cap', 9);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 0', '0', 9);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 1', '1', 9);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 2', '2', 9);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 3', '3', 9);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal 99', '99', 9);
        S_FO_EmptySpaceCapMid(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: A cap, ,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|0|A cap|0');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|0|A cap|0');
        Observer.Expect('caption A cap', 'ok|0|A cap|0');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|A cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: A cap, ,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    local procedure Start_FE_Plain()
    begin
        Clear(Row);
        Row.EPlain := Row.EPlain::Gamma;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(26);
    end;

    local procedure U_FE_Plain(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FE_Plain();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.EPlain.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FE_Plain(Word: Text; Fmt: Integer)
    begin
        Start_FE_Plain();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FE_Plain(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FE_Plain(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.EPlain.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.EPlain.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FE_Plain_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_Plain('', 0));
        Observer.Observe('space', U_FE_Plain(' ', 0));
        Observer.Observe('two spaces', U_FE_Plain('  ', 0));
        Observer.Observe('tab', U_FE_Plain(Tab(), 0));
        Observer.Observe('xyz', U_FE_Plain('xyz', 0));
        Observer.Observe('name Alpha', U_FE_Plain('Alpha', 0));
        Observer.Observe('name Beta', U_FE_Plain('Beta', 0));
        Observer.Observe('name Gamma', U_FE_Plain('Gamma', 0));
        Observer.Observe('name lower Alpha', U_FE_Plain('alpha', 0));
        Observer.Observe('caption Alpha cap', U_FE_Plain('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_FE_Plain('Beta cap', 0));
        Observer.Observe('caption Gamma cap', U_FE_Plain('Gamma cap', 0));
        Observer.Observe('ordinal 0', U_FE_Plain('0', 0));
        Observer.Observe('ordinal 5', U_FE_Plain('5', 0));
        Observer.Observe('ordinal 10', U_FE_Plain('10', 0));
        Observer.Observe('ordinal 1', U_FE_Plain('1', 0));
        Observer.Observe('ordinal 11', U_FE_Plain('11', 0));
        Observer.Observe('ordinal 99', U_FE_Plain('99', 0));
        Observer.Observe('ordinal -1', U_FE_Plain('-1', 0));
        Observer.Expect('empty', 'rejected|10|Gamma cap|10');
        Observer.Expect('space', 'rejected|10|Gamma cap|10');
        Observer.Expect('two spaces', 'rejected|10|Gamma cap|10');
        Observer.Expect('tab', 'rejected|10|Gamma cap|10');
        Observer.Expect('xyz', 'rejected|10|Gamma cap|10');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name Gamma', 'ok|10|Gamma cap|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('caption Gamma cap', 'ok|10|Gamma cap|10');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 10', 'ok|10|Gamma cap|10');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|10|Gamma cap|10');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_Plain_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_Plain(Observer, 'empty', '', 0);
        S_FE_Plain(Observer, 'space', ' ', 0);
        S_FE_Plain(Observer, 'two spaces', '  ', 0);
        S_FE_Plain(Observer, 'tab', Tab(), 0);
        S_FE_Plain(Observer, 'xyz', 'xyz', 0);
        S_FE_Plain(Observer, 'name Alpha', 'Alpha', 0);
        S_FE_Plain(Observer, 'name Beta', 'Beta', 0);
        S_FE_Plain(Observer, 'name Gamma', 'Gamma', 0);
        S_FE_Plain(Observer, 'name lower Alpha', 'alpha', 0);
        S_FE_Plain(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_FE_Plain(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_FE_Plain(Observer, 'caption Gamma cap', 'Gamma cap', 0);
        S_FE_Plain(Observer, 'ordinal 0', '0', 0);
        S_FE_Plain(Observer, 'ordinal 5', '5', 0);
        S_FE_Plain(Observer, 'ordinal 10', '10', 0);
        S_FE_Plain(Observer, 'ordinal 1', '1', 0);
        S_FE_Plain(Observer, 'ordinal 11', '11', 0);
        S_FE_Plain(Observer, 'ordinal 99', '99', 0);
        S_FE_Plain(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name Gamma', 'ok|10|Gamma cap|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('caption Gamma cap', 'ok|10|Gamma cap|10');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 10', 'ok|10|Gamma cap|10');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|10|Gamma cap|10');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FE_Plain_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_Plain('', 9));
        Observer.Observe('space', U_FE_Plain(' ', 9));
        Observer.Observe('two spaces', U_FE_Plain('  ', 9));
        Observer.Observe('tab', U_FE_Plain(Tab(), 9));
        Observer.Observe('xyz', U_FE_Plain('xyz', 9));
        Observer.Observe('name Alpha', U_FE_Plain('Alpha', 9));
        Observer.Observe('name Beta', U_FE_Plain('Beta', 9));
        Observer.Observe('name Gamma', U_FE_Plain('Gamma', 9));
        Observer.Observe('name lower Alpha', U_FE_Plain('alpha', 9));
        Observer.Observe('caption Alpha cap', U_FE_Plain('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_FE_Plain('Beta cap', 9));
        Observer.Observe('caption Gamma cap', U_FE_Plain('Gamma cap', 9));
        Observer.Observe('ordinal 0', U_FE_Plain('0', 9));
        Observer.Observe('ordinal 5', U_FE_Plain('5', 9));
        Observer.Observe('ordinal 10', U_FE_Plain('10', 9));
        Observer.Observe('ordinal 1', U_FE_Plain('1', 9));
        Observer.Observe('ordinal 11', U_FE_Plain('11', 9));
        Observer.Observe('ordinal 99', U_FE_Plain('99', 9));
        Observer.Observe('ordinal -1', U_FE_Plain('-1', 9));
        Observer.Expect('empty', 'rejected|10|Gamma cap|10');
        Observer.Expect('space', 'rejected|10|Gamma cap|10');
        Observer.Expect('two spaces', 'rejected|10|Gamma cap|10');
        Observer.Expect('tab', 'rejected|10|Gamma cap|10');
        Observer.Expect('xyz', 'rejected|10|Gamma cap|10');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name Gamma', 'ok|10|Gamma cap|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('caption Gamma cap', 'ok|10|Gamma cap|10');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 10', 'ok|10|Gamma cap|10');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|10|Gamma cap|10');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_Plain_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_Plain(Observer, 'empty', '', 9);
        S_FE_Plain(Observer, 'space', ' ', 9);
        S_FE_Plain(Observer, 'two spaces', '  ', 9);
        S_FE_Plain(Observer, 'tab', Tab(), 9);
        S_FE_Plain(Observer, 'xyz', 'xyz', 9);
        S_FE_Plain(Observer, 'name Alpha', 'Alpha', 9);
        S_FE_Plain(Observer, 'name Beta', 'Beta', 9);
        S_FE_Plain(Observer, 'name Gamma', 'Gamma', 9);
        S_FE_Plain(Observer, 'name lower Alpha', 'alpha', 9);
        S_FE_Plain(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_FE_Plain(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_FE_Plain(Observer, 'caption Gamma cap', 'Gamma cap', 9);
        S_FE_Plain(Observer, 'ordinal 0', '0', 9);
        S_FE_Plain(Observer, 'ordinal 5', '5', 9);
        S_FE_Plain(Observer, 'ordinal 10', '10', 9);
        S_FE_Plain(Observer, 'ordinal 1', '1', 9);
        S_FE_Plain(Observer, 'ordinal 11', '11', 9);
        S_FE_Plain(Observer, 'ordinal 99', '99', 9);
        S_FE_Plain(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|10|Gamma cap|10');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name Gamma', 'ok|10|Gamma cap|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('caption Gamma cap', 'ok|10|Gamma cap|10');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 10', 'ok|10|Gamma cap|10');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,Gamma cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|10|Gamma cap|10');
        Observer.Verify();
    end;




    local procedure Start_FE_SpaceThenEmpty()
    begin
        Clear(Row);
        Row.ESpaceThenEmpty := Row.ESpaceThenEmpty::Beta;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(27);
    end;

    local procedure U_FE_SpaceThenEmpty(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FE_SpaceThenEmpty();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.ESpaceThenEmpty.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FE_SpaceThenEmpty(Word: Text; Fmt: Integer)
    begin
        Start_FE_SpaceThenEmpty();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FE_SpaceThenEmpty(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FE_SpaceThenEmpty(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.ESpaceThenEmpty.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.ESpaceThenEmpty.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FE_SpaceThenEmpty_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_SpaceThenEmpty('', 0));
        Observer.Observe('space', U_FE_SpaceThenEmpty(' ', 0));
        Observer.Observe('two spaces', U_FE_SpaceThenEmpty('  ', 0));
        Observer.Observe('tab', U_FE_SpaceThenEmpty(Tab(), 0));
        Observer.Observe('xyz', U_FE_SpaceThenEmpty('xyz', 0));
        Observer.Observe('name Alpha', U_FE_SpaceThenEmpty('Alpha', 0));
        Observer.Observe('name N1', U_FE_SpaceThenEmpty('N1', 0));
        Observer.Observe('name N2', U_FE_SpaceThenEmpty('N2', 0));
        Observer.Observe('name Beta', U_FE_SpaceThenEmpty('Beta', 0));
        Observer.Observe('name lower Alpha', U_FE_SpaceThenEmpty('alpha', 0));
        Observer.Observe('caption Alpha cap', U_FE_SpaceThenEmpty('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_FE_SpaceThenEmpty('Beta cap', 0));
        Observer.Observe('ordinal 0', U_FE_SpaceThenEmpty('0', 0));
        Observer.Observe('ordinal 1', U_FE_SpaceThenEmpty('1', 0));
        Observer.Observe('ordinal 2', U_FE_SpaceThenEmpty('2', 0));
        Observer.Observe('ordinal 3', U_FE_SpaceThenEmpty('3', 0));
        Observer.Observe('ordinal 4', U_FE_SpaceThenEmpty('4', 0));
        Observer.Observe('ordinal 99', U_FE_SpaceThenEmpty('99', 0));
        Observer.Observe('ordinal -1', U_FE_SpaceThenEmpty('-1', 0));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|3|Beta cap|3');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1| |1');
        Observer.Expect('name N2', 'ok|2|2|2');
        Observer.Expect('name Beta', 'ok|3|Beta cap|3');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 3', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|3|Beta cap|3');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_SpaceThenEmpty_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_SpaceThenEmpty(Observer, 'empty', '', 0);
        S_FE_SpaceThenEmpty(Observer, 'space', ' ', 0);
        S_FE_SpaceThenEmpty(Observer, 'two spaces', '  ', 0);
        S_FE_SpaceThenEmpty(Observer, 'tab', Tab(), 0);
        S_FE_SpaceThenEmpty(Observer, 'xyz', 'xyz', 0);
        S_FE_SpaceThenEmpty(Observer, 'name Alpha', 'Alpha', 0);
        S_FE_SpaceThenEmpty(Observer, 'name N1', 'N1', 0);
        S_FE_SpaceThenEmpty(Observer, 'name N2', 'N2', 0);
        S_FE_SpaceThenEmpty(Observer, 'name Beta', 'Beta', 0);
        S_FE_SpaceThenEmpty(Observer, 'name lower Alpha', 'alpha', 0);
        S_FE_SpaceThenEmpty(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_FE_SpaceThenEmpty(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 0', '0', 0);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 1', '1', 0);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 2', '2', 0);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 3', '3', 0);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 4', '4', 0);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 99', '99', 0);
        S_FE_SpaceThenEmpty(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap, ,,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|3|Beta cap|3');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1| |1');
        Observer.Expect('name N2', 'ok|2|2|2');
        Observer.Expect('name Beta', 'ok|3|Beta cap|3');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 3', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap, ,,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|3|Beta cap|3');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FE_SpaceThenEmpty_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_SpaceThenEmpty('', 9));
        Observer.Observe('space', U_FE_SpaceThenEmpty(' ', 9));
        Observer.Observe('two spaces', U_FE_SpaceThenEmpty('  ', 9));
        Observer.Observe('tab', U_FE_SpaceThenEmpty(Tab(), 9));
        Observer.Observe('xyz', U_FE_SpaceThenEmpty('xyz', 9));
        Observer.Observe('name Alpha', U_FE_SpaceThenEmpty('Alpha', 9));
        Observer.Observe('name N1', U_FE_SpaceThenEmpty('N1', 9));
        Observer.Observe('name N2', U_FE_SpaceThenEmpty('N2', 9));
        Observer.Observe('name Beta', U_FE_SpaceThenEmpty('Beta', 9));
        Observer.Observe('name lower Alpha', U_FE_SpaceThenEmpty('alpha', 9));
        Observer.Observe('caption Alpha cap', U_FE_SpaceThenEmpty('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_FE_SpaceThenEmpty('Beta cap', 9));
        Observer.Observe('ordinal 0', U_FE_SpaceThenEmpty('0', 9));
        Observer.Observe('ordinal 1', U_FE_SpaceThenEmpty('1', 9));
        Observer.Observe('ordinal 2', U_FE_SpaceThenEmpty('2', 9));
        Observer.Observe('ordinal 3', U_FE_SpaceThenEmpty('3', 9));
        Observer.Observe('ordinal 4', U_FE_SpaceThenEmpty('4', 9));
        Observer.Observe('ordinal 99', U_FE_SpaceThenEmpty('99', 9));
        Observer.Observe('ordinal -1', U_FE_SpaceThenEmpty('-1', 9));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|3|Beta cap|3');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1| |1');
        Observer.Expect('name N2', 'ok|2|2|2');
        Observer.Expect('name Beta', 'ok|3|Beta cap|3');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 3', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|3|Beta cap|3');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_SpaceThenEmpty_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_SpaceThenEmpty(Observer, 'empty', '', 9);
        S_FE_SpaceThenEmpty(Observer, 'space', ' ', 9);
        S_FE_SpaceThenEmpty(Observer, 'two spaces', '  ', 9);
        S_FE_SpaceThenEmpty(Observer, 'tab', Tab(), 9);
        S_FE_SpaceThenEmpty(Observer, 'xyz', 'xyz', 9);
        S_FE_SpaceThenEmpty(Observer, 'name Alpha', 'Alpha', 9);
        S_FE_SpaceThenEmpty(Observer, 'name N1', 'N1', 9);
        S_FE_SpaceThenEmpty(Observer, 'name N2', 'N2', 9);
        S_FE_SpaceThenEmpty(Observer, 'name Beta', 'Beta', 9);
        S_FE_SpaceThenEmpty(Observer, 'name lower Alpha', 'alpha', 9);
        S_FE_SpaceThenEmpty(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_FE_SpaceThenEmpty(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 0', '0', 9);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 1', '1', 9);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 2', '2', 9);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 3', '3', 9);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 4', '4', 9);
        S_FE_SpaceThenEmpty(Observer, 'ordinal 99', '99', 9);
        S_FE_SpaceThenEmpty(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap, ,,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|3|Beta cap|3');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1| |1');
        Observer.Expect('name N2', 'ok|2|2|2');
        Observer.Expect('name Beta', 'ok|3|Beta cap|3');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 3', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap, ,,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|3|Beta cap|3');
        Observer.Verify();
    end;




    local procedure Start_FE_Many3()
    begin
        Clear(Row);
        Row.EMany3 := Row.EMany3::Beta;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(31);
    end;

    local procedure U_FE_Many3(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FE_Many3();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.EMany3.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FE_Many3(Word: Text; Fmt: Integer)
    begin
        Start_FE_Many3();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FE_Many3(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FE_Many3(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.EMany3.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.EMany3.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FE_Many3_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_Many3('', 0));
        Observer.Observe('space', U_FE_Many3(' ', 0));
        Observer.Observe('two spaces', U_FE_Many3('  ', 0));
        Observer.Observe('tab', U_FE_Many3(Tab(), 0));
        Observer.Observe('xyz', U_FE_Many3('xyz', 0));
        Observer.Observe('name Alpha', U_FE_Many3('Alpha', 0));
        Observer.Observe('name N1', U_FE_Many3('N1', 0));
        Observer.Observe('name N2', U_FE_Many3('N2', 0));
        Observer.Observe('name N3', U_FE_Many3('N3', 0));
        Observer.Observe('name Beta', U_FE_Many3('Beta', 0));
        Observer.Observe('name lower Alpha', U_FE_Many3('alpha', 0));
        Observer.Observe('caption Alpha cap', U_FE_Many3('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_FE_Many3('Beta cap', 0));
        Observer.Observe('ordinal 0', U_FE_Many3('0', 0));
        Observer.Observe('ordinal 1', U_FE_Many3('1', 0));
        Observer.Observe('ordinal 2', U_FE_Many3('2', 0));
        Observer.Observe('ordinal 3', U_FE_Many3('3', 0));
        Observer.Observe('ordinal 4', U_FE_Many3('4', 0));
        Observer.Observe('ordinal 5', U_FE_Many3('5', 0));
        Observer.Observe('ordinal 99', U_FE_Many3('99', 0));
        Observer.Observe('ordinal -1', U_FE_Many3('-1', 0));
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz', 'rejected|4|Beta cap|4');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name N3', 'ok|3|3|3');
        Observer.Expect('name Beta', 'ok|4|Beta cap|4');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|4|Beta cap|4');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 4', 'ok|4|Beta cap|4');
        Observer.Expect('ordinal 5', 'ok|5|5|5');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|4|Beta cap|4');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_Many3_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_Many3(Observer, 'empty', '', 0);
        S_FE_Many3(Observer, 'space', ' ', 0);
        S_FE_Many3(Observer, 'two spaces', '  ', 0);
        S_FE_Many3(Observer, 'tab', Tab(), 0);
        S_FE_Many3(Observer, 'xyz', 'xyz', 0);
        S_FE_Many3(Observer, 'name Alpha', 'Alpha', 0);
        S_FE_Many3(Observer, 'name N1', 'N1', 0);
        S_FE_Many3(Observer, 'name N2', 'N2', 0);
        S_FE_Many3(Observer, 'name N3', 'N3', 0);
        S_FE_Many3(Observer, 'name Beta', 'Beta', 0);
        S_FE_Many3(Observer, 'name lower Alpha', 'alpha', 0);
        S_FE_Many3(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_FE_Many3(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_FE_Many3(Observer, 'ordinal 0', '0', 0);
        S_FE_Many3(Observer, 'ordinal 1', '1', 0);
        S_FE_Many3(Observer, 'ordinal 2', '2', 0);
        S_FE_Many3(Observer, 'ordinal 3', '3', 0);
        S_FE_Many3(Observer, 'ordinal 4', '4', 0);
        S_FE_Many3(Observer, 'ordinal 5', '5', 0);
        S_FE_Many3(Observer, 'ordinal 99', '99', 0);
        S_FE_Many3(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,, ,,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|4|Beta cap|4');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name N3', 'ok|3|3|3');
        Observer.Expect('name Beta', 'ok|4|Beta cap|4');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|4|Beta cap|4');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 4', 'ok|4|Beta cap|4');
        Observer.Expect('ordinal 5', 'ok|5|5|5');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,, ,,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|4|Beta cap|4');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FE_Many3_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_Many3('', 9));
        Observer.Observe('space', U_FE_Many3(' ', 9));
        Observer.Observe('two spaces', U_FE_Many3('  ', 9));
        Observer.Observe('tab', U_FE_Many3(Tab(), 9));
        Observer.Observe('xyz', U_FE_Many3('xyz', 9));
        Observer.Observe('name Alpha', U_FE_Many3('Alpha', 9));
        Observer.Observe('name N1', U_FE_Many3('N1', 9));
        Observer.Observe('name N2', U_FE_Many3('N2', 9));
        Observer.Observe('name N3', U_FE_Many3('N3', 9));
        Observer.Observe('name Beta', U_FE_Many3('Beta', 9));
        Observer.Observe('name lower Alpha', U_FE_Many3('alpha', 9));
        Observer.Observe('caption Alpha cap', U_FE_Many3('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_FE_Many3('Beta cap', 9));
        Observer.Observe('ordinal 0', U_FE_Many3('0', 9));
        Observer.Observe('ordinal 1', U_FE_Many3('1', 9));
        Observer.Observe('ordinal 2', U_FE_Many3('2', 9));
        Observer.Observe('ordinal 3', U_FE_Many3('3', 9));
        Observer.Observe('ordinal 4', U_FE_Many3('4', 9));
        Observer.Observe('ordinal 5', U_FE_Many3('5', 9));
        Observer.Observe('ordinal 99', U_FE_Many3('99', 9));
        Observer.Observe('ordinal -1', U_FE_Many3('-1', 9));
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz', 'rejected|4|Beta cap|4');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name N3', 'ok|3|3|3');
        Observer.Expect('name Beta', 'ok|4|Beta cap|4');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|4|Beta cap|4');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 4', 'ok|4|Beta cap|4');
        Observer.Expect('ordinal 5', 'ok|5|5|5');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|4|Beta cap|4');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_Many3_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_Many3(Observer, 'empty', '', 9);
        S_FE_Many3(Observer, 'space', ' ', 9);
        S_FE_Many3(Observer, 'two spaces', '  ', 9);
        S_FE_Many3(Observer, 'tab', Tab(), 9);
        S_FE_Many3(Observer, 'xyz', 'xyz', 9);
        S_FE_Many3(Observer, 'name Alpha', 'Alpha', 9);
        S_FE_Many3(Observer, 'name N1', 'N1', 9);
        S_FE_Many3(Observer, 'name N2', 'N2', 9);
        S_FE_Many3(Observer, 'name N3', 'N3', 9);
        S_FE_Many3(Observer, 'name Beta', 'Beta', 9);
        S_FE_Many3(Observer, 'name lower Alpha', 'alpha', 9);
        S_FE_Many3(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_FE_Many3(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_FE_Many3(Observer, 'ordinal 0', '0', 9);
        S_FE_Many3(Observer, 'ordinal 1', '1', 9);
        S_FE_Many3(Observer, 'ordinal 2', '2', 9);
        S_FE_Many3(Observer, 'ordinal 3', '3', 9);
        S_FE_Many3(Observer, 'ordinal 4', '4', 9);
        S_FE_Many3(Observer, 'ordinal 5', '5', 9);
        S_FE_Many3(Observer, 'ordinal 99', '99', 9);
        S_FE_Many3(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,, ,,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|4|Beta cap|4');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name N3', 'ok|3|3|3');
        Observer.Expect('name Beta', 'ok|4|Beta cap|4');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|4|Beta cap|4');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 4', 'ok|4|Beta cap|4');
        Observer.Expect('ordinal 5', 'ok|5|5|5');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,, ,,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|4|Beta cap|4');
        Observer.Verify();
    end;




    local procedure Start_FE_X1()
    begin
        Clear(Row);
        Row.EX1 := Row.EX1::Beta;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(38);
    end;

    local procedure U_FE_X1(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FE_X1();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.EX1.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FE_X1(Word: Text; Fmt: Integer)
    begin
        Start_FE_X1();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FE_X1(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FE_X1(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.EX1.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.EX1.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FE_X1_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_X1('', 0));
        Observer.Observe('space', U_FE_X1(' ', 0));
        Observer.Observe('two spaces', U_FE_X1('  ', 0));
        Observer.Observe('tab', U_FE_X1(Tab(), 0));
        Observer.Observe('xyz', U_FE_X1('xyz', 0));
        Observer.Observe('name Alpha', U_FE_X1('Alpha', 0));
        Observer.Observe('name Beta', U_FE_X1('Beta', 0));
        Observer.Observe('name ExtE', U_FE_X1('ExtE', 0));
        Observer.Observe('name lower Alpha', U_FE_X1('alpha', 0));
        Observer.Observe('caption Alpha cap', U_FE_X1('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_FE_X1('Beta cap', 0));
        Observer.Observe('ordinal 0', U_FE_X1('0', 0));
        Observer.Observe('ordinal 1', U_FE_X1('1', 0));
        Observer.Observe('ordinal 10', U_FE_X1('10', 0));
        Observer.Observe('ordinal 11', U_FE_X1('11', 0));
        Observer.Observe('ordinal 99', U_FE_X1('99', 0));
        Observer.Observe('ordinal -1', U_FE_X1('-1', 0));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_X1_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_X1(Observer, 'empty', '', 0);
        S_FE_X1(Observer, 'space', ' ', 0);
        S_FE_X1(Observer, 'two spaces', '  ', 0);
        S_FE_X1(Observer, 'tab', Tab(), 0);
        S_FE_X1(Observer, 'xyz', 'xyz', 0);
        S_FE_X1(Observer, 'name Alpha', 'Alpha', 0);
        S_FE_X1(Observer, 'name Beta', 'Beta', 0);
        S_FE_X1(Observer, 'name ExtE', 'ExtE', 0);
        S_FE_X1(Observer, 'name lower Alpha', 'alpha', 0);
        S_FE_X1(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_FE_X1(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_FE_X1(Observer, 'ordinal 0', '0', 0);
        S_FE_X1(Observer, 'ordinal 1', '1', 0);
        S_FE_X1(Observer, 'ordinal 10', '10', 0);
        S_FE_X1(Observer, 'ordinal 11', '11', 0);
        S_FE_X1(Observer, 'ordinal 99', '99', 0);
        S_FE_X1(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FE_X1_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_X1('', 9));
        Observer.Observe('space', U_FE_X1(' ', 9));
        Observer.Observe('two spaces', U_FE_X1('  ', 9));
        Observer.Observe('tab', U_FE_X1(Tab(), 9));
        Observer.Observe('xyz', U_FE_X1('xyz', 9));
        Observer.Observe('name Alpha', U_FE_X1('Alpha', 9));
        Observer.Observe('name Beta', U_FE_X1('Beta', 9));
        Observer.Observe('name ExtE', U_FE_X1('ExtE', 9));
        Observer.Observe('name lower Alpha', U_FE_X1('alpha', 9));
        Observer.Observe('caption Alpha cap', U_FE_X1('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_FE_X1('Beta cap', 9));
        Observer.Observe('ordinal 0', U_FE_X1('0', 9));
        Observer.Observe('ordinal 1', U_FE_X1('1', 9));
        Observer.Observe('ordinal 10', U_FE_X1('10', 9));
        Observer.Observe('ordinal 11', U_FE_X1('11', 9));
        Observer.Observe('ordinal 99', U_FE_X1('99', 9));
        Observer.Observe('ordinal -1', U_FE_X1('-1', 9));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_X1_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_X1(Observer, 'empty', '', 9);
        S_FE_X1(Observer, 'space', ' ', 9);
        S_FE_X1(Observer, 'two spaces', '  ', 9);
        S_FE_X1(Observer, 'tab', Tab(), 9);
        S_FE_X1(Observer, 'xyz', 'xyz', 9);
        S_FE_X1(Observer, 'name Alpha', 'Alpha', 9);
        S_FE_X1(Observer, 'name Beta', 'Beta', 9);
        S_FE_X1(Observer, 'name ExtE', 'ExtE', 9);
        S_FE_X1(Observer, 'name lower Alpha', 'alpha', 9);
        S_FE_X1(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_FE_X1(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_FE_X1(Observer, 'ordinal 0', '0', 9);
        S_FE_X1(Observer, 'ordinal 1', '1', 9);
        S_FE_X1(Observer, 'ordinal 10', '10', 9);
        S_FE_X1(Observer, 'ordinal 11', '11', 9);
        S_FE_X1(Observer, 'ordinal 99', '99', 9);
        S_FE_X1(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    local procedure Start_FE_X9()
    begin
        Clear(Row);
        Row.EX9 := Row.EX9::Beta;
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(46);
    end;

    local procedure U_FE_X9(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_FE_X9();
        if Fmt = 9 then
            Ok := Evaluate(FldRef, Word, 9)
        else
            Ok := Evaluate(FldRef, Word);
        RecRef.SetTable(Row);
        exit(Show(Ok, Row.EX9.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
    end;

    [TryFunction]
    local procedure T_FE_X9(Word: Text; Fmt: Integer)
    begin
        Start_FE_X9();
        if Fmt = 9 then
            Evaluate(FldRef, Word, 9)
        else
            Evaluate(FldRef, Word);
    end;

    local procedure S_FE_X9(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_FE_X9(Word, Fmt) then begin
            RecRef.SetTable(Row);
            Observer.Observe(Name, Show(true, Row.EX9.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            RecRef.SetTable(Row);
            Observer.Observe(Name + '|after', Show(false, Row.EX9.AsInteger(), Format(FldRef), Format(FldRef, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_FE_X9_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_X9('', 0));
        Observer.Observe('space', U_FE_X9(' ', 0));
        Observer.Observe('two spaces', U_FE_X9('  ', 0));
        Observer.Observe('tab', U_FE_X9(Tab(), 0));
        Observer.Observe('xyz', U_FE_X9('xyz', 0));
        Observer.Observe('name Alpha', U_FE_X9('Alpha', 0));
        Observer.Observe('name Beta', U_FE_X9('Beta', 0));
        Observer.Observe('name ExtE', U_FE_X9('ExtE', 0));
        Observer.Observe('name ExtS', U_FE_X9('ExtS', 0));
        Observer.Observe('name lower Alpha', U_FE_X9('alpha', 0));
        Observer.Observe('caption Alpha cap', U_FE_X9('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_FE_X9('Beta cap', 0));
        Observer.Observe('ordinal 0', U_FE_X9('0', 0));
        Observer.Observe('ordinal 1', U_FE_X9('1', 0));
        Observer.Observe('ordinal 10', U_FE_X9('10', 0));
        Observer.Observe('ordinal 20', U_FE_X9('20', 0));
        Observer.Observe('ordinal 21', U_FE_X9('21', 0));
        Observer.Observe('ordinal 99', U_FE_X9('99', 0));
        Observer.Observe('ordinal -1', U_FE_X9('-1', 0));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name ExtS', 'ok|20| |20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 21', 'ok|21|21|21');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_X9_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_X9(Observer, 'empty', '', 0);
        S_FE_X9(Observer, 'space', ' ', 0);
        S_FE_X9(Observer, 'two spaces', '  ', 0);
        S_FE_X9(Observer, 'tab', Tab(), 0);
        S_FE_X9(Observer, 'xyz', 'xyz', 0);
        S_FE_X9(Observer, 'name Alpha', 'Alpha', 0);
        S_FE_X9(Observer, 'name Beta', 'Beta', 0);
        S_FE_X9(Observer, 'name ExtE', 'ExtE', 0);
        S_FE_X9(Observer, 'name ExtS', 'ExtS', 0);
        S_FE_X9(Observer, 'name lower Alpha', 'alpha', 0);
        S_FE_X9(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_FE_X9(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_FE_X9(Observer, 'ordinal 0', '0', 0);
        S_FE_X9(Observer, 'ordinal 1', '1', 0);
        S_FE_X9(Observer, 'ordinal 10', '10', 0);
        S_FE_X9(Observer, 'ordinal 20', '20', 0);
        S_FE_X9(Observer, 'ordinal 21', '21', 0);
        S_FE_X9(Observer, 'ordinal 99', '99', 0);
        S_FE_X9(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name ExtS', 'ok|20| |20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 21', 'ok|21|21|21');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_FE_X9_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_FE_X9('', 9));
        Observer.Observe('space', U_FE_X9(' ', 9));
        Observer.Observe('two spaces', U_FE_X9('  ', 9));
        Observer.Observe('tab', U_FE_X9(Tab(), 9));
        Observer.Observe('xyz', U_FE_X9('xyz', 9));
        Observer.Observe('name Alpha', U_FE_X9('Alpha', 9));
        Observer.Observe('name Beta', U_FE_X9('Beta', 9));
        Observer.Observe('name ExtE', U_FE_X9('ExtE', 9));
        Observer.Observe('name ExtS', U_FE_X9('ExtS', 9));
        Observer.Observe('name lower Alpha', U_FE_X9('alpha', 9));
        Observer.Observe('caption Alpha cap', U_FE_X9('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_FE_X9('Beta cap', 9));
        Observer.Observe('ordinal 0', U_FE_X9('0', 9));
        Observer.Observe('ordinal 1', U_FE_X9('1', 9));
        Observer.Observe('ordinal 10', U_FE_X9('10', 9));
        Observer.Observe('ordinal 20', U_FE_X9('20', 9));
        Observer.Observe('ordinal 21', U_FE_X9('21', 9));
        Observer.Observe('ordinal 99', U_FE_X9('99', 9));
        Observer.Observe('ordinal -1', U_FE_X9('-1', 9));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name ExtS', 'ok|20| |20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 21', 'ok|21|21|21');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_FE_X9_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_FE_X9(Observer, 'empty', '', 9);
        S_FE_X9(Observer, 'space', ' ', 9);
        S_FE_X9(Observer, 'two spaces', '  ', 9);
        S_FE_X9(Observer, 'tab', Tab(), 9);
        S_FE_X9(Observer, 'xyz', 'xyz', 9);
        S_FE_X9(Observer, 'name Alpha', 'Alpha', 9);
        S_FE_X9(Observer, 'name Beta', 'Beta', 9);
        S_FE_X9(Observer, 'name ExtE', 'ExtE', 9);
        S_FE_X9(Observer, 'name ExtS', 'ExtS', 9);
        S_FE_X9(Observer, 'name lower Alpha', 'alpha', 9);
        S_FE_X9(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_FE_X9(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_FE_X9(Observer, 'ordinal 0', '0', 9);
        S_FE_X9(Observer, 'ordinal 1', '1', 9);
        S_FE_X9(Observer, 'ordinal 10', '10', 9);
        S_FE_X9(Observer, 'ordinal 20', '20', 9);
        S_FE_X9(Observer, 'ordinal 21', '21', 9);
        S_FE_X9(Observer, 'ordinal 99', '99', 9);
        S_FE_X9(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name ExtS', 'ok|20| |20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 21', 'ok|21|21|21');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;



}
