// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of EvalOptionEnumTextObjects.al
// Probe: from al-runner issue 9468 (Evaluate of a text into Option and Enum targets, shapes beyond EvalOptionBlankCaptions.al). Each test reads the texts
//   '', ' ', two blanks, a TAB, 'xyz', member names (also in lower case), captions and ordinals (members, the count, 99 and -1) into the target, once with
//   the result used and once as a statement, each without a format number and with format number 9. Per text it records the return value, the ordinal
//   after the call, Format of the result without and with format 9 (used form), and the error text and code with the ordinal after the call (statement
//   form). The start value is the last member declared in the base enum or option, so a kept value shows.
//   Targets: the same enums as EvalEnumVarTextForms.al, as Enum fields of a temporary record.
// Facts: see the Expect lines. BC 27.5, 28.5 and 29.0 gave identical values for every cell, so there is no version guard.
// BC versions: 27+ (tested by the corpus CI matrix)

codeunit 80834 "LT OEM Enum Field Evaluate"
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

    local procedure Start_EF_Plain()
    begin
        Clear(Row);
        Row.EPlain := Row.EPlain::Gamma;
    end;

    local procedure U_EF_Plain(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_Plain();
        if Fmt = 9 then
            Ok := Evaluate(Row.EPlain, Word, 9)
        else
            Ok := Evaluate(Row.EPlain, Word);
        
        exit(Show(Ok, Row.EPlain.AsInteger(), Format(Row.EPlain), Format(Row.EPlain, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_Plain(Word: Text; Fmt: Integer)
    begin
        Start_EF_Plain();
        if Fmt = 9 then
            Evaluate(Row.EPlain, Word, 9)
        else
            Evaluate(Row.EPlain, Word);
    end;

    local procedure S_EF_Plain(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_Plain(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EPlain.AsInteger(), Format(Row.EPlain), Format(Row.EPlain, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EPlain.AsInteger(), Format(Row.EPlain), Format(Row.EPlain, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_Plain_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Plain('', 0));
        Observer.Observe('space', U_EF_Plain(' ', 0));
        Observer.Observe('two spaces', U_EF_Plain('  ', 0));
        Observer.Observe('tab', U_EF_Plain(Tab(), 0));
        Observer.Observe('xyz', U_EF_Plain('xyz', 0));
        Observer.Observe('name Alpha', U_EF_Plain('Alpha', 0));
        Observer.Observe('name Beta', U_EF_Plain('Beta', 0));
        Observer.Observe('name Gamma', U_EF_Plain('Gamma', 0));
        Observer.Observe('name lower Alpha', U_EF_Plain('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_Plain('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_Plain('Beta cap', 0));
        Observer.Observe('caption Gamma cap', U_EF_Plain('Gamma cap', 0));
        Observer.Observe('ordinal 0', U_EF_Plain('0', 0));
        Observer.Observe('ordinal 5', U_EF_Plain('5', 0));
        Observer.Observe('ordinal 10', U_EF_Plain('10', 0));
        Observer.Observe('ordinal 1', U_EF_Plain('1', 0));
        Observer.Observe('ordinal 11', U_EF_Plain('11', 0));
        Observer.Observe('ordinal 99', U_EF_Plain('99', 0));
        Observer.Observe('ordinal -1', U_EF_Plain('-1', 0));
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
    procedure OEM_EF_Plain_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Plain(Observer, 'empty', '', 0);
        S_EF_Plain(Observer, 'space', ' ', 0);
        S_EF_Plain(Observer, 'two spaces', '  ', 0);
        S_EF_Plain(Observer, 'tab', Tab(), 0);
        S_EF_Plain(Observer, 'xyz', 'xyz', 0);
        S_EF_Plain(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_Plain(Observer, 'name Beta', 'Beta', 0);
        S_EF_Plain(Observer, 'name Gamma', 'Gamma', 0);
        S_EF_Plain(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_Plain(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_Plain(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_Plain(Observer, 'caption Gamma cap', 'Gamma cap', 0);
        S_EF_Plain(Observer, 'ordinal 0', '0', 0);
        S_EF_Plain(Observer, 'ordinal 5', '5', 0);
        S_EF_Plain(Observer, 'ordinal 10', '10', 0);
        S_EF_Plain(Observer, 'ordinal 1', '1', 0);
        S_EF_Plain(Observer, 'ordinal 11', '11', 0);
        S_EF_Plain(Observer, 'ordinal 99', '99', 0);
        S_EF_Plain(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_EF_Plain_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Plain('', 9));
        Observer.Observe('space', U_EF_Plain(' ', 9));
        Observer.Observe('two spaces', U_EF_Plain('  ', 9));
        Observer.Observe('tab', U_EF_Plain(Tab(), 9));
        Observer.Observe('xyz', U_EF_Plain('xyz', 9));
        Observer.Observe('name Alpha', U_EF_Plain('Alpha', 9));
        Observer.Observe('name Beta', U_EF_Plain('Beta', 9));
        Observer.Observe('name Gamma', U_EF_Plain('Gamma', 9));
        Observer.Observe('name lower Alpha', U_EF_Plain('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_Plain('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_Plain('Beta cap', 9));
        Observer.Observe('caption Gamma cap', U_EF_Plain('Gamma cap', 9));
        Observer.Observe('ordinal 0', U_EF_Plain('0', 9));
        Observer.Observe('ordinal 5', U_EF_Plain('5', 9));
        Observer.Observe('ordinal 10', U_EF_Plain('10', 9));
        Observer.Observe('ordinal 1', U_EF_Plain('1', 9));
        Observer.Observe('ordinal 11', U_EF_Plain('11', 9));
        Observer.Observe('ordinal 99', U_EF_Plain('99', 9));
        Observer.Observe('ordinal -1', U_EF_Plain('-1', 9));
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
    procedure OEM_EF_Plain_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Plain(Observer, 'empty', '', 9);
        S_EF_Plain(Observer, 'space', ' ', 9);
        S_EF_Plain(Observer, 'two spaces', '  ', 9);
        S_EF_Plain(Observer, 'tab', Tab(), 9);
        S_EF_Plain(Observer, 'xyz', 'xyz', 9);
        S_EF_Plain(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_Plain(Observer, 'name Beta', 'Beta', 9);
        S_EF_Plain(Observer, 'name Gamma', 'Gamma', 9);
        S_EF_Plain(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_Plain(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_Plain(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_Plain(Observer, 'caption Gamma cap', 'Gamma cap', 9);
        S_EF_Plain(Observer, 'ordinal 0', '0', 9);
        S_EF_Plain(Observer, 'ordinal 5', '5', 9);
        S_EF_Plain(Observer, 'ordinal 10', '10', 9);
        S_EF_Plain(Observer, 'ordinal 1', '1', 9);
        S_EF_Plain(Observer, 'ordinal 11', '11', 9);
        S_EF_Plain(Observer, 'ordinal 99', '99', 9);
        S_EF_Plain(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_EF_SpaceThenEmpty()
    begin
        Clear(Row);
        Row.ESpaceThenEmpty := Row.ESpaceThenEmpty::Beta;
    end;

    local procedure U_EF_SpaceThenEmpty(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_SpaceThenEmpty();
        if Fmt = 9 then
            Ok := Evaluate(Row.ESpaceThenEmpty, Word, 9)
        else
            Ok := Evaluate(Row.ESpaceThenEmpty, Word);
        
        exit(Show(Ok, Row.ESpaceThenEmpty.AsInteger(), Format(Row.ESpaceThenEmpty), Format(Row.ESpaceThenEmpty, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_SpaceThenEmpty(Word: Text; Fmt: Integer)
    begin
        Start_EF_SpaceThenEmpty();
        if Fmt = 9 then
            Evaluate(Row.ESpaceThenEmpty, Word, 9)
        else
            Evaluate(Row.ESpaceThenEmpty, Word);
    end;

    local procedure S_EF_SpaceThenEmpty(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_SpaceThenEmpty(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.ESpaceThenEmpty.AsInteger(), Format(Row.ESpaceThenEmpty), Format(Row.ESpaceThenEmpty, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.ESpaceThenEmpty.AsInteger(), Format(Row.ESpaceThenEmpty), Format(Row.ESpaceThenEmpty, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_SpaceThenEmpty_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_SpaceThenEmpty('', 0));
        Observer.Observe('space', U_EF_SpaceThenEmpty(' ', 0));
        Observer.Observe('two spaces', U_EF_SpaceThenEmpty('  ', 0));
        Observer.Observe('tab', U_EF_SpaceThenEmpty(Tab(), 0));
        Observer.Observe('xyz', U_EF_SpaceThenEmpty('xyz', 0));
        Observer.Observe('name Alpha', U_EF_SpaceThenEmpty('Alpha', 0));
        Observer.Observe('name N1', U_EF_SpaceThenEmpty('N1', 0));
        Observer.Observe('name N2', U_EF_SpaceThenEmpty('N2', 0));
        Observer.Observe('name Beta', U_EF_SpaceThenEmpty('Beta', 0));
        Observer.Observe('name lower Alpha', U_EF_SpaceThenEmpty('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_SpaceThenEmpty('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_SpaceThenEmpty('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_SpaceThenEmpty('0', 0));
        Observer.Observe('ordinal 1', U_EF_SpaceThenEmpty('1', 0));
        Observer.Observe('ordinal 2', U_EF_SpaceThenEmpty('2', 0));
        Observer.Observe('ordinal 3', U_EF_SpaceThenEmpty('3', 0));
        Observer.Observe('ordinal 4', U_EF_SpaceThenEmpty('4', 0));
        Observer.Observe('ordinal 99', U_EF_SpaceThenEmpty('99', 0));
        Observer.Observe('ordinal -1', U_EF_SpaceThenEmpty('-1', 0));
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
    procedure OEM_EF_SpaceThenEmpty_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_SpaceThenEmpty(Observer, 'empty', '', 0);
        S_EF_SpaceThenEmpty(Observer, 'space', ' ', 0);
        S_EF_SpaceThenEmpty(Observer, 'two spaces', '  ', 0);
        S_EF_SpaceThenEmpty(Observer, 'tab', Tab(), 0);
        S_EF_SpaceThenEmpty(Observer, 'xyz', 'xyz', 0);
        S_EF_SpaceThenEmpty(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_SpaceThenEmpty(Observer, 'name N1', 'N1', 0);
        S_EF_SpaceThenEmpty(Observer, 'name N2', 'N2', 0);
        S_EF_SpaceThenEmpty(Observer, 'name Beta', 'Beta', 0);
        S_EF_SpaceThenEmpty(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_SpaceThenEmpty(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_SpaceThenEmpty(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 0', '0', 0);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 1', '1', 0);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 2', '2', 0);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 3', '3', 0);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 4', '4', 0);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 99', '99', 0);
        S_EF_SpaceThenEmpty(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_EF_SpaceThenEmpty_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_SpaceThenEmpty('', 9));
        Observer.Observe('space', U_EF_SpaceThenEmpty(' ', 9));
        Observer.Observe('two spaces', U_EF_SpaceThenEmpty('  ', 9));
        Observer.Observe('tab', U_EF_SpaceThenEmpty(Tab(), 9));
        Observer.Observe('xyz', U_EF_SpaceThenEmpty('xyz', 9));
        Observer.Observe('name Alpha', U_EF_SpaceThenEmpty('Alpha', 9));
        Observer.Observe('name N1', U_EF_SpaceThenEmpty('N1', 9));
        Observer.Observe('name N2', U_EF_SpaceThenEmpty('N2', 9));
        Observer.Observe('name Beta', U_EF_SpaceThenEmpty('Beta', 9));
        Observer.Observe('name lower Alpha', U_EF_SpaceThenEmpty('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_SpaceThenEmpty('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_SpaceThenEmpty('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_SpaceThenEmpty('0', 9));
        Observer.Observe('ordinal 1', U_EF_SpaceThenEmpty('1', 9));
        Observer.Observe('ordinal 2', U_EF_SpaceThenEmpty('2', 9));
        Observer.Observe('ordinal 3', U_EF_SpaceThenEmpty('3', 9));
        Observer.Observe('ordinal 4', U_EF_SpaceThenEmpty('4', 9));
        Observer.Observe('ordinal 99', U_EF_SpaceThenEmpty('99', 9));
        Observer.Observe('ordinal -1', U_EF_SpaceThenEmpty('-1', 9));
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
    procedure OEM_EF_SpaceThenEmpty_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_SpaceThenEmpty(Observer, 'empty', '', 9);
        S_EF_SpaceThenEmpty(Observer, 'space', ' ', 9);
        S_EF_SpaceThenEmpty(Observer, 'two spaces', '  ', 9);
        S_EF_SpaceThenEmpty(Observer, 'tab', Tab(), 9);
        S_EF_SpaceThenEmpty(Observer, 'xyz', 'xyz', 9);
        S_EF_SpaceThenEmpty(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_SpaceThenEmpty(Observer, 'name N1', 'N1', 9);
        S_EF_SpaceThenEmpty(Observer, 'name N2', 'N2', 9);
        S_EF_SpaceThenEmpty(Observer, 'name Beta', 'Beta', 9);
        S_EF_SpaceThenEmpty(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_SpaceThenEmpty(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_SpaceThenEmpty(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 0', '0', 9);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 1', '1', 9);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 2', '2', 9);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 3', '3', 9);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 4', '4', 9);
        S_EF_SpaceThenEmpty(Observer, 'ordinal 99', '99', 9);
        S_EF_SpaceThenEmpty(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_EF_EmptyThenSpace()
    begin
        Clear(Row);
        Row.EEmptyThenSpace := Row.EEmptyThenSpace::Beta;
    end;

    local procedure U_EF_EmptyThenSpace(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_EmptyThenSpace();
        if Fmt = 9 then
            Ok := Evaluate(Row.EEmptyThenSpace, Word, 9)
        else
            Ok := Evaluate(Row.EEmptyThenSpace, Word);
        
        exit(Show(Ok, Row.EEmptyThenSpace.AsInteger(), Format(Row.EEmptyThenSpace), Format(Row.EEmptyThenSpace, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_EmptyThenSpace(Word: Text; Fmt: Integer)
    begin
        Start_EF_EmptyThenSpace();
        if Fmt = 9 then
            Evaluate(Row.EEmptyThenSpace, Word, 9)
        else
            Evaluate(Row.EEmptyThenSpace, Word);
    end;

    local procedure S_EF_EmptyThenSpace(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_EmptyThenSpace(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EEmptyThenSpace.AsInteger(), Format(Row.EEmptyThenSpace), Format(Row.EEmptyThenSpace, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EEmptyThenSpace.AsInteger(), Format(Row.EEmptyThenSpace), Format(Row.EEmptyThenSpace, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_EmptyThenSpace_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_EmptyThenSpace('', 0));
        Observer.Observe('space', U_EF_EmptyThenSpace(' ', 0));
        Observer.Observe('two spaces', U_EF_EmptyThenSpace('  ', 0));
        Observer.Observe('tab', U_EF_EmptyThenSpace(Tab(), 0));
        Observer.Observe('xyz', U_EF_EmptyThenSpace('xyz', 0));
        Observer.Observe('name Alpha', U_EF_EmptyThenSpace('Alpha', 0));
        Observer.Observe('name N1', U_EF_EmptyThenSpace('N1', 0));
        Observer.Observe('name N2', U_EF_EmptyThenSpace('N2', 0));
        Observer.Observe('name Beta', U_EF_EmptyThenSpace('Beta', 0));
        Observer.Observe('name lower Alpha', U_EF_EmptyThenSpace('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_EmptyThenSpace('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_EmptyThenSpace('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_EmptyThenSpace('0', 0));
        Observer.Observe('ordinal 1', U_EF_EmptyThenSpace('1', 0));
        Observer.Observe('ordinal 2', U_EF_EmptyThenSpace('2', 0));
        Observer.Observe('ordinal 3', U_EF_EmptyThenSpace('3', 0));
        Observer.Observe('ordinal 4', U_EF_EmptyThenSpace('4', 0));
        Observer.Observe('ordinal 99', U_EF_EmptyThenSpace('99', 0));
        Observer.Observe('ordinal -1', U_EF_EmptyThenSpace('-1', 0));
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz', 'rejected|3|Beta cap|3');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name Beta', 'ok|3|Beta cap|3');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|3|Beta cap|3');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_EmptyThenSpace_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_EmptyThenSpace(Observer, 'empty', '', 0);
        S_EF_EmptyThenSpace(Observer, 'space', ' ', 0);
        S_EF_EmptyThenSpace(Observer, 'two spaces', '  ', 0);
        S_EF_EmptyThenSpace(Observer, 'tab', Tab(), 0);
        S_EF_EmptyThenSpace(Observer, 'xyz', 'xyz', 0);
        S_EF_EmptyThenSpace(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_EmptyThenSpace(Observer, 'name N1', 'N1', 0);
        S_EF_EmptyThenSpace(Observer, 'name N2', 'N2', 0);
        S_EF_EmptyThenSpace(Observer, 'name Beta', 'Beta', 0);
        S_EF_EmptyThenSpace(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_EmptyThenSpace(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_EmptyThenSpace(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_EmptyThenSpace(Observer, 'ordinal 0', '0', 0);
        S_EF_EmptyThenSpace(Observer, 'ordinal 1', '1', 0);
        S_EF_EmptyThenSpace(Observer, 'ordinal 2', '2', 0);
        S_EF_EmptyThenSpace(Observer, 'ordinal 3', '3', 0);
        S_EF_EmptyThenSpace(Observer, 'ordinal 4', '4', 0);
        S_EF_EmptyThenSpace(Observer, 'ordinal 99', '99', 0);
        S_EF_EmptyThenSpace(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,, ,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|3|Beta cap|3');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name Beta', 'ok|3|Beta cap|3');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,, ,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|3|Beta cap|3');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_EmptyThenSpace_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_EmptyThenSpace('', 9));
        Observer.Observe('space', U_EF_EmptyThenSpace(' ', 9));
        Observer.Observe('two spaces', U_EF_EmptyThenSpace('  ', 9));
        Observer.Observe('tab', U_EF_EmptyThenSpace(Tab(), 9));
        Observer.Observe('xyz', U_EF_EmptyThenSpace('xyz', 9));
        Observer.Observe('name Alpha', U_EF_EmptyThenSpace('Alpha', 9));
        Observer.Observe('name N1', U_EF_EmptyThenSpace('N1', 9));
        Observer.Observe('name N2', U_EF_EmptyThenSpace('N2', 9));
        Observer.Observe('name Beta', U_EF_EmptyThenSpace('Beta', 9));
        Observer.Observe('name lower Alpha', U_EF_EmptyThenSpace('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_EmptyThenSpace('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_EmptyThenSpace('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_EmptyThenSpace('0', 9));
        Observer.Observe('ordinal 1', U_EF_EmptyThenSpace('1', 9));
        Observer.Observe('ordinal 2', U_EF_EmptyThenSpace('2', 9));
        Observer.Observe('ordinal 3', U_EF_EmptyThenSpace('3', 9));
        Observer.Observe('ordinal 4', U_EF_EmptyThenSpace('4', 9));
        Observer.Observe('ordinal 99', U_EF_EmptyThenSpace('99', 9));
        Observer.Observe('ordinal -1', U_EF_EmptyThenSpace('-1', 9));
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz', 'rejected|3|Beta cap|3');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name Beta', 'ok|3|Beta cap|3');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|3|Beta cap|3');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_EmptyThenSpace_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_EmptyThenSpace(Observer, 'empty', '', 9);
        S_EF_EmptyThenSpace(Observer, 'space', ' ', 9);
        S_EF_EmptyThenSpace(Observer, 'two spaces', '  ', 9);
        S_EF_EmptyThenSpace(Observer, 'tab', Tab(), 9);
        S_EF_EmptyThenSpace(Observer, 'xyz', 'xyz', 9);
        S_EF_EmptyThenSpace(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_EmptyThenSpace(Observer, 'name N1', 'N1', 9);
        S_EF_EmptyThenSpace(Observer, 'name N2', 'N2', 9);
        S_EF_EmptyThenSpace(Observer, 'name Beta', 'Beta', 9);
        S_EF_EmptyThenSpace(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_EmptyThenSpace(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_EmptyThenSpace(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_EmptyThenSpace(Observer, 'ordinal 0', '0', 9);
        S_EF_EmptyThenSpace(Observer, 'ordinal 1', '1', 9);
        S_EF_EmptyThenSpace(Observer, 'ordinal 2', '2', 9);
        S_EF_EmptyThenSpace(Observer, 'ordinal 3', '3', 9);
        S_EF_EmptyThenSpace(Observer, 'ordinal 4', '4', 9);
        S_EF_EmptyThenSpace(Observer, 'ordinal 99', '99', 9);
        S_EF_EmptyThenSpace(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,, ,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|3|Beta cap|3');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name Beta', 'ok|3|Beta cap|3');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|Beta cap|3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,, ,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|3|Beta cap|3');
        Observer.Verify();
    end;




    local procedure Start_EF_SpaceMid()
    begin
        Clear(Row);
        Row.ESpaceMid := Row.ESpaceMid::Beta;
    end;

    local procedure U_EF_SpaceMid(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_SpaceMid();
        if Fmt = 9 then
            Ok := Evaluate(Row.ESpaceMid, Word, 9)
        else
            Ok := Evaluate(Row.ESpaceMid, Word);
        
        exit(Show(Ok, Row.ESpaceMid.AsInteger(), Format(Row.ESpaceMid), Format(Row.ESpaceMid, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_SpaceMid(Word: Text; Fmt: Integer)
    begin
        Start_EF_SpaceMid();
        if Fmt = 9 then
            Evaluate(Row.ESpaceMid, Word, 9)
        else
            Evaluate(Row.ESpaceMid, Word);
    end;

    local procedure S_EF_SpaceMid(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_SpaceMid(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.ESpaceMid.AsInteger(), Format(Row.ESpaceMid), Format(Row.ESpaceMid, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.ESpaceMid.AsInteger(), Format(Row.ESpaceMid), Format(Row.ESpaceMid, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_SpaceMid_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_SpaceMid('', 0));
        Observer.Observe('space', U_EF_SpaceMid(' ', 0));
        Observer.Observe('two spaces', U_EF_SpaceMid('  ', 0));
        Observer.Observe('tab', U_EF_SpaceMid(Tab(), 0));
        Observer.Observe('xyz', U_EF_SpaceMid('xyz', 0));
        Observer.Observe('name Alpha', U_EF_SpaceMid('Alpha', 0));
        Observer.Observe('name None', U_EF_SpaceMid('None', 0));
        Observer.Observe('name Beta', U_EF_SpaceMid('Beta', 0));
        Observer.Observe('name lower Alpha', U_EF_SpaceMid('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_SpaceMid('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_SpaceMid('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_SpaceMid('0', 0));
        Observer.Observe('ordinal 1', U_EF_SpaceMid('1', 0));
        Observer.Observe('ordinal 2', U_EF_SpaceMid('2', 0));
        Observer.Observe('ordinal 3', U_EF_SpaceMid('3', 0));
        Observer.Observe('ordinal 99', U_EF_SpaceMid('99', 0));
        Observer.Observe('ordinal -1', U_EF_SpaceMid('-1', 0));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name None', 'ok|1| |1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_SpaceMid_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_SpaceMid(Observer, 'empty', '', 0);
        S_EF_SpaceMid(Observer, 'space', ' ', 0);
        S_EF_SpaceMid(Observer, 'two spaces', '  ', 0);
        S_EF_SpaceMid(Observer, 'tab', Tab(), 0);
        S_EF_SpaceMid(Observer, 'xyz', 'xyz', 0);
        S_EF_SpaceMid(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_SpaceMid(Observer, 'name None', 'None', 0);
        S_EF_SpaceMid(Observer, 'name Beta', 'Beta', 0);
        S_EF_SpaceMid(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_SpaceMid(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_SpaceMid(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_SpaceMid(Observer, 'ordinal 0', '0', 0);
        S_EF_SpaceMid(Observer, 'ordinal 1', '1', 0);
        S_EF_SpaceMid(Observer, 'ordinal 2', '2', 0);
        S_EF_SpaceMid(Observer, 'ordinal 3', '3', 0);
        S_EF_SpaceMid(Observer, 'ordinal 99', '99', 0);
        S_EF_SpaceMid(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap, ,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name None', 'ok|1| |1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap, ,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_SpaceMid_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_SpaceMid('', 9));
        Observer.Observe('space', U_EF_SpaceMid(' ', 9));
        Observer.Observe('two spaces', U_EF_SpaceMid('  ', 9));
        Observer.Observe('tab', U_EF_SpaceMid(Tab(), 9));
        Observer.Observe('xyz', U_EF_SpaceMid('xyz', 9));
        Observer.Observe('name Alpha', U_EF_SpaceMid('Alpha', 9));
        Observer.Observe('name None', U_EF_SpaceMid('None', 9));
        Observer.Observe('name Beta', U_EF_SpaceMid('Beta', 9));
        Observer.Observe('name lower Alpha', U_EF_SpaceMid('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_SpaceMid('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_SpaceMid('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_SpaceMid('0', 9));
        Observer.Observe('ordinal 1', U_EF_SpaceMid('1', 9));
        Observer.Observe('ordinal 2', U_EF_SpaceMid('2', 9));
        Observer.Observe('ordinal 3', U_EF_SpaceMid('3', 9));
        Observer.Observe('ordinal 99', U_EF_SpaceMid('99', 9));
        Observer.Observe('ordinal -1', U_EF_SpaceMid('-1', 9));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name None', 'ok|1| |1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_SpaceMid_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_SpaceMid(Observer, 'empty', '', 9);
        S_EF_SpaceMid(Observer, 'space', ' ', 9);
        S_EF_SpaceMid(Observer, 'two spaces', '  ', 9);
        S_EF_SpaceMid(Observer, 'tab', Tab(), 9);
        S_EF_SpaceMid(Observer, 'xyz', 'xyz', 9);
        S_EF_SpaceMid(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_SpaceMid(Observer, 'name None', 'None', 9);
        S_EF_SpaceMid(Observer, 'name Beta', 'Beta', 9);
        S_EF_SpaceMid(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_SpaceMid(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_SpaceMid(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_SpaceMid(Observer, 'ordinal 0', '0', 9);
        S_EF_SpaceMid(Observer, 'ordinal 1', '1', 9);
        S_EF_SpaceMid(Observer, 'ordinal 2', '2', 9);
        S_EF_SpaceMid(Observer, 'ordinal 3', '3', 9);
        S_EF_SpaceMid(Observer, 'ordinal 99', '99', 9);
        S_EF_SpaceMid(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap, ,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name None', 'ok|1| |1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap, ,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;




    local procedure Start_EF_Last()
    begin
        Clear(Row);
        Row.ELast := Row.ELast::Blank;
    end;

    local procedure U_EF_Last(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_Last();
        if Fmt = 9 then
            Ok := Evaluate(Row.ELast, Word, 9)
        else
            Ok := Evaluate(Row.ELast, Word);
        
        exit(Show(Ok, Row.ELast.AsInteger(), Format(Row.ELast), Format(Row.ELast, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_Last(Word: Text; Fmt: Integer)
    begin
        Start_EF_Last();
        if Fmt = 9 then
            Evaluate(Row.ELast, Word, 9)
        else
            Evaluate(Row.ELast, Word);
    end;

    local procedure S_EF_Last(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_Last(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.ELast.AsInteger(), Format(Row.ELast), Format(Row.ELast, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.ELast.AsInteger(), Format(Row.ELast), Format(Row.ELast, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_Last_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Last('', 0));
        Observer.Observe('space', U_EF_Last(' ', 0));
        Observer.Observe('two spaces', U_EF_Last('  ', 0));
        Observer.Observe('tab', U_EF_Last(Tab(), 0));
        Observer.Observe('xyz', U_EF_Last('xyz', 0));
        Observer.Observe('name Alpha', U_EF_Last('Alpha', 0));
        Observer.Observe('name Beta', U_EF_Last('Beta', 0));
        Observer.Observe('name Blank', U_EF_Last('Blank', 0));
        Observer.Observe('name lower Alpha', U_EF_Last('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_Last('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_Last('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_Last('0', 0));
        Observer.Observe('ordinal 5', U_EF_Last('5', 0));
        Observer.Observe('ordinal 10', U_EF_Last('10', 0));
        Observer.Observe('ordinal 1', U_EF_Last('1', 0));
        Observer.Observe('ordinal 11', U_EF_Last('11', 0));
        Observer.Observe('ordinal 99', U_EF_Last('99', 0));
        Observer.Observe('ordinal -1', U_EF_Last('-1', 0));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|10|10|10');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name Blank', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|10|10|10');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_Last_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Last(Observer, 'empty', '', 0);
        S_EF_Last(Observer, 'space', ' ', 0);
        S_EF_Last(Observer, 'two spaces', '  ', 0);
        S_EF_Last(Observer, 'tab', Tab(), 0);
        S_EF_Last(Observer, 'xyz', 'xyz', 0);
        S_EF_Last(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_Last(Observer, 'name Beta', 'Beta', 0);
        S_EF_Last(Observer, 'name Blank', 'Blank', 0);
        S_EF_Last(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_Last(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_Last(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_Last(Observer, 'ordinal 0', '0', 0);
        S_EF_Last(Observer, 'ordinal 5', '5', 0);
        S_EF_Last(Observer, 'ordinal 10', '10', 0);
        S_EF_Last(Observer, 'ordinal 1', '1', 0);
        S_EF_Last(Observer, 'ordinal 11', '11', 0);
        S_EF_Last(Observer, 'ordinal 99', '99', 0);
        S_EF_Last(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|10|10|10');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name Blank', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|10|10|10');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_Last_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Last('', 9));
        Observer.Observe('space', U_EF_Last(' ', 9));
        Observer.Observe('two spaces', U_EF_Last('  ', 9));
        Observer.Observe('tab', U_EF_Last(Tab(), 9));
        Observer.Observe('xyz', U_EF_Last('xyz', 9));
        Observer.Observe('name Alpha', U_EF_Last('Alpha', 9));
        Observer.Observe('name Beta', U_EF_Last('Beta', 9));
        Observer.Observe('name Blank', U_EF_Last('Blank', 9));
        Observer.Observe('name lower Alpha', U_EF_Last('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_Last('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_Last('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_Last('0', 9));
        Observer.Observe('ordinal 5', U_EF_Last('5', 9));
        Observer.Observe('ordinal 10', U_EF_Last('10', 9));
        Observer.Observe('ordinal 1', U_EF_Last('1', 9));
        Observer.Observe('ordinal 11', U_EF_Last('11', 9));
        Observer.Observe('ordinal 99', U_EF_Last('99', 9));
        Observer.Observe('ordinal -1', U_EF_Last('-1', 9));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|10|10|10');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name Blank', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|10|10|10');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_Last_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Last(Observer, 'empty', '', 9);
        S_EF_Last(Observer, 'space', ' ', 9);
        S_EF_Last(Observer, 'two spaces', '  ', 9);
        S_EF_Last(Observer, 'tab', Tab(), 9);
        S_EF_Last(Observer, 'xyz', 'xyz', 9);
        S_EF_Last(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_Last(Observer, 'name Beta', 'Beta', 9);
        S_EF_Last(Observer, 'name Blank', 'Blank', 9);
        S_EF_Last(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_Last(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_Last(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_Last(Observer, 'ordinal 0', '0', 9);
        S_EF_Last(Observer, 'ordinal 5', '5', 9);
        S_EF_Last(Observer, 'ordinal 10', '10', 9);
        S_EF_Last(Observer, 'ordinal 1', '1', 9);
        S_EF_Last(Observer, 'ordinal 11', '11', 9);
        S_EF_Last(Observer, 'ordinal 99', '99', 9);
        S_EF_Last(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|10|10|10');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name Blank', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|10|10|10');
        Observer.Verify();
    end;




    local procedure Start_EF_Many3()
    begin
        Clear(Row);
        Row.EMany3 := Row.EMany3::Beta;
    end;

    local procedure U_EF_Many3(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_Many3();
        if Fmt = 9 then
            Ok := Evaluate(Row.EMany3, Word, 9)
        else
            Ok := Evaluate(Row.EMany3, Word);
        
        exit(Show(Ok, Row.EMany3.AsInteger(), Format(Row.EMany3), Format(Row.EMany3, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_Many3(Word: Text; Fmt: Integer)
    begin
        Start_EF_Many3();
        if Fmt = 9 then
            Evaluate(Row.EMany3, Word, 9)
        else
            Evaluate(Row.EMany3, Word);
    end;

    local procedure S_EF_Many3(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_Many3(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EMany3.AsInteger(), Format(Row.EMany3), Format(Row.EMany3, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EMany3.AsInteger(), Format(Row.EMany3), Format(Row.EMany3, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_Many3_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Many3('', 0));
        Observer.Observe('space', U_EF_Many3(' ', 0));
        Observer.Observe('two spaces', U_EF_Many3('  ', 0));
        Observer.Observe('tab', U_EF_Many3(Tab(), 0));
        Observer.Observe('xyz', U_EF_Many3('xyz', 0));
        Observer.Observe('name Alpha', U_EF_Many3('Alpha', 0));
        Observer.Observe('name N1', U_EF_Many3('N1', 0));
        Observer.Observe('name N2', U_EF_Many3('N2', 0));
        Observer.Observe('name N3', U_EF_Many3('N3', 0));
        Observer.Observe('name Beta', U_EF_Many3('Beta', 0));
        Observer.Observe('name lower Alpha', U_EF_Many3('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_Many3('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_Many3('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_Many3('0', 0));
        Observer.Observe('ordinal 1', U_EF_Many3('1', 0));
        Observer.Observe('ordinal 2', U_EF_Many3('2', 0));
        Observer.Observe('ordinal 3', U_EF_Many3('3', 0));
        Observer.Observe('ordinal 4', U_EF_Many3('4', 0));
        Observer.Observe('ordinal 5', U_EF_Many3('5', 0));
        Observer.Observe('ordinal 99', U_EF_Many3('99', 0));
        Observer.Observe('ordinal -1', U_EF_Many3('-1', 0));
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
    procedure OEM_EF_Many3_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Many3(Observer, 'empty', '', 0);
        S_EF_Many3(Observer, 'space', ' ', 0);
        S_EF_Many3(Observer, 'two spaces', '  ', 0);
        S_EF_Many3(Observer, 'tab', Tab(), 0);
        S_EF_Many3(Observer, 'xyz', 'xyz', 0);
        S_EF_Many3(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_Many3(Observer, 'name N1', 'N1', 0);
        S_EF_Many3(Observer, 'name N2', 'N2', 0);
        S_EF_Many3(Observer, 'name N3', 'N3', 0);
        S_EF_Many3(Observer, 'name Beta', 'Beta', 0);
        S_EF_Many3(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_Many3(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_Many3(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_Many3(Observer, 'ordinal 0', '0', 0);
        S_EF_Many3(Observer, 'ordinal 1', '1', 0);
        S_EF_Many3(Observer, 'ordinal 2', '2', 0);
        S_EF_Many3(Observer, 'ordinal 3', '3', 0);
        S_EF_Many3(Observer, 'ordinal 4', '4', 0);
        S_EF_Many3(Observer, 'ordinal 5', '5', 0);
        S_EF_Many3(Observer, 'ordinal 99', '99', 0);
        S_EF_Many3(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_EF_Many3_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Many3('', 9));
        Observer.Observe('space', U_EF_Many3(' ', 9));
        Observer.Observe('two spaces', U_EF_Many3('  ', 9));
        Observer.Observe('tab', U_EF_Many3(Tab(), 9));
        Observer.Observe('xyz', U_EF_Many3('xyz', 9));
        Observer.Observe('name Alpha', U_EF_Many3('Alpha', 9));
        Observer.Observe('name N1', U_EF_Many3('N1', 9));
        Observer.Observe('name N2', U_EF_Many3('N2', 9));
        Observer.Observe('name N3', U_EF_Many3('N3', 9));
        Observer.Observe('name Beta', U_EF_Many3('Beta', 9));
        Observer.Observe('name lower Alpha', U_EF_Many3('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_Many3('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_Many3('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_Many3('0', 9));
        Observer.Observe('ordinal 1', U_EF_Many3('1', 9));
        Observer.Observe('ordinal 2', U_EF_Many3('2', 9));
        Observer.Observe('ordinal 3', U_EF_Many3('3', 9));
        Observer.Observe('ordinal 4', U_EF_Many3('4', 9));
        Observer.Observe('ordinal 5', U_EF_Many3('5', 9));
        Observer.Observe('ordinal 99', U_EF_Many3('99', 9));
        Observer.Observe('ordinal -1', U_EF_Many3('-1', 9));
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
    procedure OEM_EF_Many3_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Many3(Observer, 'empty', '', 9);
        S_EF_Many3(Observer, 'space', ' ', 9);
        S_EF_Many3(Observer, 'two spaces', '  ', 9);
        S_EF_Many3(Observer, 'tab', Tab(), 9);
        S_EF_Many3(Observer, 'xyz', 'xyz', 9);
        S_EF_Many3(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_Many3(Observer, 'name N1', 'N1', 9);
        S_EF_Many3(Observer, 'name N2', 'N2', 9);
        S_EF_Many3(Observer, 'name N3', 'N3', 9);
        S_EF_Many3(Observer, 'name Beta', 'Beta', 9);
        S_EF_Many3(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_Many3(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_Many3(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_Many3(Observer, 'ordinal 0', '0', 9);
        S_EF_Many3(Observer, 'ordinal 1', '1', 9);
        S_EF_Many3(Observer, 'ordinal 2', '2', 9);
        S_EF_Many3(Observer, 'ordinal 3', '3', 9);
        S_EF_Many3(Observer, 'ordinal 4', '4', 9);
        S_EF_Many3(Observer, 'ordinal 5', '5', 9);
        S_EF_Many3(Observer, 'ordinal 99', '99', 9);
        S_EF_Many3(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_EF_Many4()
    begin
        Clear(Row);
        Row.EMany4 := Row.EMany4::Beta;
    end;

    local procedure U_EF_Many4(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_Many4();
        if Fmt = 9 then
            Ok := Evaluate(Row.EMany4, Word, 9)
        else
            Ok := Evaluate(Row.EMany4, Word);
        
        exit(Show(Ok, Row.EMany4.AsInteger(), Format(Row.EMany4), Format(Row.EMany4, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_Many4(Word: Text; Fmt: Integer)
    begin
        Start_EF_Many4();
        if Fmt = 9 then
            Evaluate(Row.EMany4, Word, 9)
        else
            Evaluate(Row.EMany4, Word);
    end;

    local procedure S_EF_Many4(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_Many4(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EMany4.AsInteger(), Format(Row.EMany4), Format(Row.EMany4, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EMany4.AsInteger(), Format(Row.EMany4), Format(Row.EMany4, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_Many4_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Many4('', 0));
        Observer.Observe('space', U_EF_Many4(' ', 0));
        Observer.Observe('two spaces', U_EF_Many4('  ', 0));
        Observer.Observe('tab', U_EF_Many4(Tab(), 0));
        Observer.Observe('xyz', U_EF_Many4('xyz', 0));
        Observer.Observe('name Alpha', U_EF_Many4('Alpha', 0));
        Observer.Observe('name N1', U_EF_Many4('N1', 0));
        Observer.Observe('name N2', U_EF_Many4('N2', 0));
        Observer.Observe('name N3', U_EF_Many4('N3', 0));
        Observer.Observe('name N4', U_EF_Many4('N4', 0));
        Observer.Observe('name Beta', U_EF_Many4('Beta', 0));
        Observer.Observe('name lower Alpha', U_EF_Many4('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_Many4('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_Many4('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_Many4('0', 0));
        Observer.Observe('ordinal 1', U_EF_Many4('1', 0));
        Observer.Observe('ordinal 2', U_EF_Many4('2', 0));
        Observer.Observe('ordinal 3', U_EF_Many4('3', 0));
        Observer.Observe('ordinal 4', U_EF_Many4('4', 0));
        Observer.Observe('ordinal 5', U_EF_Many4('5', 0));
        Observer.Observe('ordinal 6', U_EF_Many4('6', 0));
        Observer.Observe('ordinal 99', U_EF_Many4('99', 0));
        Observer.Observe('ordinal -1', U_EF_Many4('-1', 0));
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz', 'rejected|5|Beta cap|5');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name N3', 'ok|3|  |3');
        Observer.Expect('name N4', 'ok|4|4|4');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|  |3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 6', 'ok|6|6|6');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|5|Beta cap|5');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_Many4_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Many4(Observer, 'empty', '', 0);
        S_EF_Many4(Observer, 'space', ' ', 0);
        S_EF_Many4(Observer, 'two spaces', '  ', 0);
        S_EF_Many4(Observer, 'tab', Tab(), 0);
        S_EF_Many4(Observer, 'xyz', 'xyz', 0);
        S_EF_Many4(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_Many4(Observer, 'name N1', 'N1', 0);
        S_EF_Many4(Observer, 'name N2', 'N2', 0);
        S_EF_Many4(Observer, 'name N3', 'N3', 0);
        S_EF_Many4(Observer, 'name N4', 'N4', 0);
        S_EF_Many4(Observer, 'name Beta', 'Beta', 0);
        S_EF_Many4(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_Many4(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_Many4(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_Many4(Observer, 'ordinal 0', '0', 0);
        S_EF_Many4(Observer, 'ordinal 1', '1', 0);
        S_EF_Many4(Observer, 'ordinal 2', '2', 0);
        S_EF_Many4(Observer, 'ordinal 3', '3', 0);
        S_EF_Many4(Observer, 'ordinal 4', '4', 0);
        S_EF_Many4(Observer, 'ordinal 5', '5', 0);
        S_EF_Many4(Observer, 'ordinal 6', '6', 0);
        S_EF_Many4(Observer, 'ordinal 99', '99', 0);
        S_EF_Many4(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,, ,  ,,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|5|Beta cap|5');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name N3', 'ok|3|  |3');
        Observer.Expect('name N4', 'ok|4|4|4');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|  |3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 6', 'ok|6|6|6');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,, ,  ,,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|5|Beta cap|5');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_Many4_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Many4('', 9));
        Observer.Observe('space', U_EF_Many4(' ', 9));
        Observer.Observe('two spaces', U_EF_Many4('  ', 9));
        Observer.Observe('tab', U_EF_Many4(Tab(), 9));
        Observer.Observe('xyz', U_EF_Many4('xyz', 9));
        Observer.Observe('name Alpha', U_EF_Many4('Alpha', 9));
        Observer.Observe('name N1', U_EF_Many4('N1', 9));
        Observer.Observe('name N2', U_EF_Many4('N2', 9));
        Observer.Observe('name N3', U_EF_Many4('N3', 9));
        Observer.Observe('name N4', U_EF_Many4('N4', 9));
        Observer.Observe('name Beta', U_EF_Many4('Beta', 9));
        Observer.Observe('name lower Alpha', U_EF_Many4('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_Many4('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_Many4('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_Many4('0', 9));
        Observer.Observe('ordinal 1', U_EF_Many4('1', 9));
        Observer.Observe('ordinal 2', U_EF_Many4('2', 9));
        Observer.Observe('ordinal 3', U_EF_Many4('3', 9));
        Observer.Observe('ordinal 4', U_EF_Many4('4', 9));
        Observer.Observe('ordinal 5', U_EF_Many4('5', 9));
        Observer.Observe('ordinal 6', U_EF_Many4('6', 9));
        Observer.Observe('ordinal 99', U_EF_Many4('99', 9));
        Observer.Observe('ordinal -1', U_EF_Many4('-1', 9));
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz', 'rejected|5|Beta cap|5');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name N3', 'ok|3|  |3');
        Observer.Expect('name N4', 'ok|4|4|4');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|  |3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 6', 'ok|6|6|6');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|5|Beta cap|5');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_Many4_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Many4(Observer, 'empty', '', 9);
        S_EF_Many4(Observer, 'space', ' ', 9);
        S_EF_Many4(Observer, 'two spaces', '  ', 9);
        S_EF_Many4(Observer, 'tab', Tab(), 9);
        S_EF_Many4(Observer, 'xyz', 'xyz', 9);
        S_EF_Many4(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_Many4(Observer, 'name N1', 'N1', 9);
        S_EF_Many4(Observer, 'name N2', 'N2', 9);
        S_EF_Many4(Observer, 'name N3', 'N3', 9);
        S_EF_Many4(Observer, 'name N4', 'N4', 9);
        S_EF_Many4(Observer, 'name Beta', 'Beta', 9);
        S_EF_Many4(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_Many4(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_Many4(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_Many4(Observer, 'ordinal 0', '0', 9);
        S_EF_Many4(Observer, 'ordinal 1', '1', 9);
        S_EF_Many4(Observer, 'ordinal 2', '2', 9);
        S_EF_Many4(Observer, 'ordinal 3', '3', 9);
        S_EF_Many4(Observer, 'ordinal 4', '4', 9);
        S_EF_Many4(Observer, 'ordinal 5', '5', 9);
        S_EF_Many4(Observer, 'ordinal 6', '6', 9);
        S_EF_Many4(Observer, 'ordinal 99', '99', 9);
        S_EF_Many4(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,, ,  ,,Beta cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|5|Beta cap|5');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name N1', 'ok|1|1|1');
        Observer.Expect('name N2', 'ok|2| |2');
        Observer.Expect('name N3', 'ok|3|  |3');
        Observer.Expect('name N4', 'ok|4|4|4');
        Observer.Expect('name Beta', 'ok|5|Beta cap|5');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2| |2');
        Observer.Expect('ordinal 3', 'ok|3|  |3');
        Observer.Expect('ordinal 4', 'ok|4|4|4');
        Observer.Expect('ordinal 5', 'ok|5|Beta cap|5');
        Observer.Expect('ordinal 6', 'ok|6|6|6');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,, ,  ,,Beta cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|5|Beta cap|5');
        Observer.Verify();
    end;




    local procedure Start_EF_Rev1()
    begin
        Clear(Row);
        Row.ERev1 := Row.ERev1::RevC;
    end;

    local procedure U_EF_Rev1(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_Rev1();
        if Fmt = 9 then
            Ok := Evaluate(Row.ERev1, Word, 9)
        else
            Ok := Evaluate(Row.ERev1, Word);
        
        exit(Show(Ok, Row.ERev1.AsInteger(), Format(Row.ERev1), Format(Row.ERev1, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_Rev1(Word: Text; Fmt: Integer)
    begin
        Start_EF_Rev1();
        if Fmt = 9 then
            Evaluate(Row.ERev1, Word, 9)
        else
            Evaluate(Row.ERev1, Word);
    end;

    local procedure S_EF_Rev1(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_Rev1(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.ERev1.AsInteger(), Format(Row.ERev1), Format(Row.ERev1, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.ERev1.AsInteger(), Format(Row.ERev1), Format(Row.ERev1, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_Rev1_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Rev1('', 0));
        Observer.Observe('space', U_EF_Rev1(' ', 0));
        Observer.Observe('two spaces', U_EF_Rev1('  ', 0));
        Observer.Observe('tab', U_EF_Rev1(Tab(), 0));
        Observer.Observe('xyz', U_EF_Rev1('xyz', 0));
        Observer.Observe('name RevA', U_EF_Rev1('RevA', 0));
        Observer.Observe('name RevB', U_EF_Rev1('RevB', 0));
        Observer.Observe('name RevC', U_EF_Rev1('RevC', 0));
        Observer.Observe('name lower RevA', U_EF_Rev1('reva', 0));
        Observer.Observe('caption Rev cap', U_EF_Rev1('Rev cap', 0));
        Observer.Observe('ordinal 10', U_EF_Rev1('10', 0));
        Observer.Observe('ordinal 5', U_EF_Rev1('5', 0));
        Observer.Observe('ordinal 1', U_EF_Rev1('1', 0));
        Observer.Observe('ordinal 11', U_EF_Rev1('11', 0));
        Observer.Observe('ordinal 99', U_EF_Rev1('99', 0));
        Observer.Observe('ordinal -1', U_EF_Rev1('-1', 0));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|1|Rev cap|1');
        Observer.Expect('name RevA', 'ok|10|10|10');
        Observer.Expect('name RevB', 'ok|5| |5');
        Observer.Expect('name RevC', 'ok|1|Rev cap|1');
        Observer.Expect('name lower RevA', 'ok|10|10|10');
        Observer.Expect('caption Rev cap', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 5', 'ok|5| |5');
        Observer.Expect('ordinal 1', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Rev cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_Rev1_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Rev1(Observer, 'empty', '', 0);
        S_EF_Rev1(Observer, 'space', ' ', 0);
        S_EF_Rev1(Observer, 'two spaces', '  ', 0);
        S_EF_Rev1(Observer, 'tab', Tab(), 0);
        S_EF_Rev1(Observer, 'xyz', 'xyz', 0);
        S_EF_Rev1(Observer, 'name RevA', 'RevA', 0);
        S_EF_Rev1(Observer, 'name RevB', 'RevB', 0);
        S_EF_Rev1(Observer, 'name RevC', 'RevC', 0);
        S_EF_Rev1(Observer, 'name lower RevA', 'reva', 0);
        S_EF_Rev1(Observer, 'caption Rev cap', 'Rev cap', 0);
        S_EF_Rev1(Observer, 'ordinal 10', '10', 0);
        S_EF_Rev1(Observer, 'ordinal 5', '5', 0);
        S_EF_Rev1(Observer, 'ordinal 1', '1', 0);
        S_EF_Rev1(Observer, 'ordinal 11', '11', 0);
        S_EF_Rev1(Observer, 'ordinal 99', '99', 0);
        S_EF_Rev1(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: , ,Rev cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Rev cap|1');
        Observer.Expect('name RevA', 'ok|10|10|10');
        Observer.Expect('name RevB', 'ok|5| |5');
        Observer.Expect('name RevC', 'ok|1|Rev cap|1');
        Observer.Expect('name lower RevA', 'ok|10|10|10');
        Observer.Expect('caption Rev cap', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 5', 'ok|5| |5');
        Observer.Expect('ordinal 1', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: , ,Rev cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Rev cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_Rev1_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Rev1('', 9));
        Observer.Observe('space', U_EF_Rev1(' ', 9));
        Observer.Observe('two spaces', U_EF_Rev1('  ', 9));
        Observer.Observe('tab', U_EF_Rev1(Tab(), 9));
        Observer.Observe('xyz', U_EF_Rev1('xyz', 9));
        Observer.Observe('name RevA', U_EF_Rev1('RevA', 9));
        Observer.Observe('name RevB', U_EF_Rev1('RevB', 9));
        Observer.Observe('name RevC', U_EF_Rev1('RevC', 9));
        Observer.Observe('name lower RevA', U_EF_Rev1('reva', 9));
        Observer.Observe('caption Rev cap', U_EF_Rev1('Rev cap', 9));
        Observer.Observe('ordinal 10', U_EF_Rev1('10', 9));
        Observer.Observe('ordinal 5', U_EF_Rev1('5', 9));
        Observer.Observe('ordinal 1', U_EF_Rev1('1', 9));
        Observer.Observe('ordinal 11', U_EF_Rev1('11', 9));
        Observer.Observe('ordinal 99', U_EF_Rev1('99', 9));
        Observer.Observe('ordinal -1', U_EF_Rev1('-1', 9));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|1|Rev cap|1');
        Observer.Expect('name RevA', 'ok|10|10|10');
        Observer.Expect('name RevB', 'ok|5| |5');
        Observer.Expect('name RevC', 'ok|1|Rev cap|1');
        Observer.Expect('name lower RevA', 'ok|10|10|10');
        Observer.Expect('caption Rev cap', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 5', 'ok|5| |5');
        Observer.Expect('ordinal 1', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Rev cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_Rev1_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Rev1(Observer, 'empty', '', 9);
        S_EF_Rev1(Observer, 'space', ' ', 9);
        S_EF_Rev1(Observer, 'two spaces', '  ', 9);
        S_EF_Rev1(Observer, 'tab', Tab(), 9);
        S_EF_Rev1(Observer, 'xyz', 'xyz', 9);
        S_EF_Rev1(Observer, 'name RevA', 'RevA', 9);
        S_EF_Rev1(Observer, 'name RevB', 'RevB', 9);
        S_EF_Rev1(Observer, 'name RevC', 'RevC', 9);
        S_EF_Rev1(Observer, 'name lower RevA', 'reva', 9);
        S_EF_Rev1(Observer, 'caption Rev cap', 'Rev cap', 9);
        S_EF_Rev1(Observer, 'ordinal 10', '10', 9);
        S_EF_Rev1(Observer, 'ordinal 5', '5', 9);
        S_EF_Rev1(Observer, 'ordinal 1', '1', 9);
        S_EF_Rev1(Observer, 'ordinal 11', '11', 9);
        S_EF_Rev1(Observer, 'ordinal 99', '99', 9);
        S_EF_Rev1(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: , ,Rev cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Rev cap|1');
        Observer.Expect('name RevA', 'ok|10|10|10');
        Observer.Expect('name RevB', 'ok|5| |5');
        Observer.Expect('name RevC', 'ok|1|Rev cap|1');
        Observer.Expect('name lower RevA', 'ok|10|10|10');
        Observer.Expect('caption Rev cap', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 5', 'ok|5| |5');
        Observer.Expect('ordinal 1', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: , ,Rev cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Rev cap|1');
        Observer.Verify();
    end;




    local procedure Start_EF_Rev2()
    begin
        Clear(Row);
        Row.ERev2 := Row.ERev2::RevC;
    end;

    local procedure U_EF_Rev2(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_Rev2();
        if Fmt = 9 then
            Ok := Evaluate(Row.ERev2, Word, 9)
        else
            Ok := Evaluate(Row.ERev2, Word);
        
        exit(Show(Ok, Row.ERev2.AsInteger(), Format(Row.ERev2), Format(Row.ERev2, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_Rev2(Word: Text; Fmt: Integer)
    begin
        Start_EF_Rev2();
        if Fmt = 9 then
            Evaluate(Row.ERev2, Word, 9)
        else
            Evaluate(Row.ERev2, Word);
    end;

    local procedure S_EF_Rev2(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_Rev2(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.ERev2.AsInteger(), Format(Row.ERev2), Format(Row.ERev2, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.ERev2.AsInteger(), Format(Row.ERev2), Format(Row.ERev2, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_Rev2_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Rev2('', 0));
        Observer.Observe('space', U_EF_Rev2(' ', 0));
        Observer.Observe('two spaces', U_EF_Rev2('  ', 0));
        Observer.Observe('tab', U_EF_Rev2(Tab(), 0));
        Observer.Observe('xyz', U_EF_Rev2('xyz', 0));
        Observer.Observe('name RevA', U_EF_Rev2('RevA', 0));
        Observer.Observe('name RevB', U_EF_Rev2('RevB', 0));
        Observer.Observe('name RevC', U_EF_Rev2('RevC', 0));
        Observer.Observe('name lower RevA', U_EF_Rev2('reva', 0));
        Observer.Observe('caption Rev cap', U_EF_Rev2('Rev cap', 0));
        Observer.Observe('ordinal 10', U_EF_Rev2('10', 0));
        Observer.Observe('ordinal 5', U_EF_Rev2('5', 0));
        Observer.Observe('ordinal 1', U_EF_Rev2('1', 0));
        Observer.Observe('ordinal 11', U_EF_Rev2('11', 0));
        Observer.Observe('ordinal 99', U_EF_Rev2('99', 0));
        Observer.Observe('ordinal -1', U_EF_Rev2('-1', 0));
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz', 'rejected|1|Rev cap|1');
        Observer.Expect('name RevA', 'ok|10| |10');
        Observer.Expect('name RevB', 'ok|5|5|5');
        Observer.Expect('name RevC', 'ok|1|Rev cap|1');
        Observer.Expect('name lower RevA', 'ok|10| |10');
        Observer.Expect('caption Rev cap', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 5', 'ok|5|5|5');
        Observer.Expect('ordinal 1', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Rev cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_Rev2_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Rev2(Observer, 'empty', '', 0);
        S_EF_Rev2(Observer, 'space', ' ', 0);
        S_EF_Rev2(Observer, 'two spaces', '  ', 0);
        S_EF_Rev2(Observer, 'tab', Tab(), 0);
        S_EF_Rev2(Observer, 'xyz', 'xyz', 0);
        S_EF_Rev2(Observer, 'name RevA', 'RevA', 0);
        S_EF_Rev2(Observer, 'name RevB', 'RevB', 0);
        S_EF_Rev2(Observer, 'name RevC', 'RevC', 0);
        S_EF_Rev2(Observer, 'name lower RevA', 'reva', 0);
        S_EF_Rev2(Observer, 'caption Rev cap', 'Rev cap', 0);
        S_EF_Rev2(Observer, 'ordinal 10', '10', 0);
        S_EF_Rev2(Observer, 'ordinal 5', '5', 0);
        S_EF_Rev2(Observer, 'ordinal 1', '1', 0);
        S_EF_Rev2(Observer, 'ordinal 11', '11', 0);
        S_EF_Rev2(Observer, 'ordinal 99', '99', 0);
        S_EF_Rev2(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are:  ,,Rev cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Rev cap|1');
        Observer.Expect('name RevA', 'ok|10| |10');
        Observer.Expect('name RevB', 'ok|5|5|5');
        Observer.Expect('name RevC', 'ok|1|Rev cap|1');
        Observer.Expect('name lower RevA', 'ok|10| |10');
        Observer.Expect('caption Rev cap', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 5', 'ok|5|5|5');
        Observer.Expect('ordinal 1', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are:  ,,Rev cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Rev cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_Rev2_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_Rev2('', 9));
        Observer.Observe('space', U_EF_Rev2(' ', 9));
        Observer.Observe('two spaces', U_EF_Rev2('  ', 9));
        Observer.Observe('tab', U_EF_Rev2(Tab(), 9));
        Observer.Observe('xyz', U_EF_Rev2('xyz', 9));
        Observer.Observe('name RevA', U_EF_Rev2('RevA', 9));
        Observer.Observe('name RevB', U_EF_Rev2('RevB', 9));
        Observer.Observe('name RevC', U_EF_Rev2('RevC', 9));
        Observer.Observe('name lower RevA', U_EF_Rev2('reva', 9));
        Observer.Observe('caption Rev cap', U_EF_Rev2('Rev cap', 9));
        Observer.Observe('ordinal 10', U_EF_Rev2('10', 9));
        Observer.Observe('ordinal 5', U_EF_Rev2('5', 9));
        Observer.Observe('ordinal 1', U_EF_Rev2('1', 9));
        Observer.Observe('ordinal 11', U_EF_Rev2('11', 9));
        Observer.Observe('ordinal 99', U_EF_Rev2('99', 9));
        Observer.Observe('ordinal -1', U_EF_Rev2('-1', 9));
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz', 'rejected|1|Rev cap|1');
        Observer.Expect('name RevA', 'ok|10| |10');
        Observer.Expect('name RevB', 'ok|5|5|5');
        Observer.Expect('name RevC', 'ok|1|Rev cap|1');
        Observer.Expect('name lower RevA', 'ok|10| |10');
        Observer.Expect('caption Rev cap', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 5', 'ok|5|5|5');
        Observer.Expect('ordinal 1', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Rev cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_Rev2_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_Rev2(Observer, 'empty', '', 9);
        S_EF_Rev2(Observer, 'space', ' ', 9);
        S_EF_Rev2(Observer, 'two spaces', '  ', 9);
        S_EF_Rev2(Observer, 'tab', Tab(), 9);
        S_EF_Rev2(Observer, 'xyz', 'xyz', 9);
        S_EF_Rev2(Observer, 'name RevA', 'RevA', 9);
        S_EF_Rev2(Observer, 'name RevB', 'RevB', 9);
        S_EF_Rev2(Observer, 'name RevC', 'RevC', 9);
        S_EF_Rev2(Observer, 'name lower RevA', 'reva', 9);
        S_EF_Rev2(Observer, 'caption Rev cap', 'Rev cap', 9);
        S_EF_Rev2(Observer, 'ordinal 10', '10', 9);
        S_EF_Rev2(Observer, 'ordinal 5', '5', 9);
        S_EF_Rev2(Observer, 'ordinal 1', '1', 9);
        S_EF_Rev2(Observer, 'ordinal 11', '11', 9);
        S_EF_Rev2(Observer, 'ordinal 99', '99', 9);
        S_EF_Rev2(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are:  ,,Rev cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Rev cap|1');
        Observer.Expect('name RevA', 'ok|10| |10');
        Observer.Expect('name RevB', 'ok|5|5|5');
        Observer.Expect('name RevC', 'ok|1|Rev cap|1');
        Observer.Expect('name lower RevA', 'ok|10| |10');
        Observer.Expect('caption Rev cap', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 5', 'ok|5|5|5');
        Observer.Expect('ordinal 1', 'ok|1|Rev cap|1');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are:  ,,Rev cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Rev cap|1');
        Observer.Verify();
    end;




    local procedure Start_EF_X10()
    begin
        Clear(Row);
        Row.EX10 := Row.EX10::Beta;
    end;

    local procedure U_EF_X10(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X10();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX10, Word, 9)
        else
            Ok := Evaluate(Row.EX10, Word);
        
        exit(Show(Ok, Row.EX10.AsInteger(), Format(Row.EX10), Format(Row.EX10, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X10(Word: Text; Fmt: Integer)
    begin
        Start_EF_X10();
        if Fmt = 9 then
            Evaluate(Row.EX10, Word, 9)
        else
            Evaluate(Row.EX10, Word);
    end;

    local procedure S_EF_X10(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X10(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX10.AsInteger(), Format(Row.EX10), Format(Row.EX10, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX10.AsInteger(), Format(Row.EX10), Format(Row.EX10, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X10_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X10('', 0));
        Observer.Observe('space', U_EF_X10(' ', 0));
        Observer.Observe('two spaces', U_EF_X10('  ', 0));
        Observer.Observe('tab', U_EF_X10(Tab(), 0));
        Observer.Observe('xyz', U_EF_X10('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X10('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X10('Beta', 0));
        Observer.Observe('name ExtE', U_EF_X10('ExtE', 0));
        Observer.Observe('name ExtS', U_EF_X10('ExtS', 0));
        Observer.Observe('name lower Alpha', U_EF_X10('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X10('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X10('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X10('0', 0));
        Observer.Observe('ordinal 1', U_EF_X10('1', 0));
        Observer.Observe('ordinal 50', U_EF_X10('50', 0));
        Observer.Observe('ordinal 20', U_EF_X10('20', 0));
        Observer.Observe('ordinal 51', U_EF_X10('51', 0));
        Observer.Observe('ordinal 99', U_EF_X10('99', 0));
        Observer.Observe('ordinal -1', U_EF_X10('-1', 0));
        Observer.Expect('empty', 'ok|50|50|50');
        Observer.Expect('space', 'ok|50|50|50');
        Observer.Expect('two spaces', 'ok|50|50|50');
        Observer.Expect('tab', 'ok|50|50|50');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|50|50|50');
        Observer.Expect('name ExtS', 'ok|20| |20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 50', 'ok|50|50|50');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 51', 'ok|51|51|51');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X10_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X10(Observer, 'empty', '', 0);
        S_EF_X10(Observer, 'space', ' ', 0);
        S_EF_X10(Observer, 'two spaces', '  ', 0);
        S_EF_X10(Observer, 'tab', Tab(), 0);
        S_EF_X10(Observer, 'xyz', 'xyz', 0);
        S_EF_X10(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X10(Observer, 'name Beta', 'Beta', 0);
        S_EF_X10(Observer, 'name ExtE', 'ExtE', 0);
        S_EF_X10(Observer, 'name ExtS', 'ExtS', 0);
        S_EF_X10(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X10(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X10(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X10(Observer, 'ordinal 0', '0', 0);
        S_EF_X10(Observer, 'ordinal 1', '1', 0);
        S_EF_X10(Observer, 'ordinal 50', '50', 0);
        S_EF_X10(Observer, 'ordinal 20', '20', 0);
        S_EF_X10(Observer, 'ordinal 51', '51', 0);
        S_EF_X10(Observer, 'ordinal 99', '99', 0);
        S_EF_X10(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|50|50|50');
        Observer.Expect('space', 'ok|50|50|50');
        Observer.Expect('two spaces', 'ok|50|50|50');
        Observer.Expect('tab', 'ok|50|50|50');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|50|50|50');
        Observer.Expect('name ExtS', 'ok|20| |20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 50', 'ok|50|50|50');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 51', 'ok|51|51|51');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X10_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X10('', 9));
        Observer.Observe('space', U_EF_X10(' ', 9));
        Observer.Observe('two spaces', U_EF_X10('  ', 9));
        Observer.Observe('tab', U_EF_X10(Tab(), 9));
        Observer.Observe('xyz', U_EF_X10('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X10('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X10('Beta', 9));
        Observer.Observe('name ExtE', U_EF_X10('ExtE', 9));
        Observer.Observe('name ExtS', U_EF_X10('ExtS', 9));
        Observer.Observe('name lower Alpha', U_EF_X10('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X10('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X10('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X10('0', 9));
        Observer.Observe('ordinal 1', U_EF_X10('1', 9));
        Observer.Observe('ordinal 50', U_EF_X10('50', 9));
        Observer.Observe('ordinal 20', U_EF_X10('20', 9));
        Observer.Observe('ordinal 51', U_EF_X10('51', 9));
        Observer.Observe('ordinal 99', U_EF_X10('99', 9));
        Observer.Observe('ordinal -1', U_EF_X10('-1', 9));
        Observer.Expect('empty', 'ok|50|50|50');
        Observer.Expect('space', 'ok|50|50|50');
        Observer.Expect('two spaces', 'ok|50|50|50');
        Observer.Expect('tab', 'ok|50|50|50');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|50|50|50');
        Observer.Expect('name ExtS', 'ok|20| |20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 50', 'ok|50|50|50');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 51', 'ok|51|51|51');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X10_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X10(Observer, 'empty', '', 9);
        S_EF_X10(Observer, 'space', ' ', 9);
        S_EF_X10(Observer, 'two spaces', '  ', 9);
        S_EF_X10(Observer, 'tab', Tab(), 9);
        S_EF_X10(Observer, 'xyz', 'xyz', 9);
        S_EF_X10(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X10(Observer, 'name Beta', 'Beta', 9);
        S_EF_X10(Observer, 'name ExtE', 'ExtE', 9);
        S_EF_X10(Observer, 'name ExtS', 'ExtS', 9);
        S_EF_X10(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X10(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X10(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X10(Observer, 'ordinal 0', '0', 9);
        S_EF_X10(Observer, 'ordinal 1', '1', 9);
        S_EF_X10(Observer, 'ordinal 50', '50', 9);
        S_EF_X10(Observer, 'ordinal 20', '20', 9);
        S_EF_X10(Observer, 'ordinal 51', '51', 9);
        S_EF_X10(Observer, 'ordinal 99', '99', 9);
        S_EF_X10(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|50|50|50');
        Observer.Expect('space', 'ok|50|50|50');
        Observer.Expect('two spaces', 'ok|50|50|50');
        Observer.Expect('tab', 'ok|50|50|50');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE', 'ok|50|50|50');
        Observer.Expect('name ExtS', 'ok|20| |20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 50', 'ok|50|50|50');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 51', 'ok|51|51|51');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    local procedure Start_EF_X11()
    begin
        Clear(Row);
        Row.EX11 := Row.EX11::Beta;
    end;

    local procedure U_EF_X11(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X11();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX11, Word, 9)
        else
            Ok := Evaluate(Row.EX11, Word);
        
        exit(Show(Ok, Row.EX11.AsInteger(), Format(Row.EX11), Format(Row.EX11, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X11(Word: Text; Fmt: Integer)
    begin
        Start_EF_X11();
        if Fmt = 9 then
            Evaluate(Row.EX11, Word, 9)
        else
            Evaluate(Row.EX11, Word);
    end;

    local procedure S_EF_X11(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X11(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX11.AsInteger(), Format(Row.EX11), Format(Row.EX11, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX11.AsInteger(), Format(Row.EX11), Format(Row.EX11, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X11_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X11('', 0));
        Observer.Observe('space', U_EF_X11(' ', 0));
        Observer.Observe('two spaces', U_EF_X11('  ', 0));
        Observer.Observe('tab', U_EF_X11(Tab(), 0));
        Observer.Observe('xyz', U_EF_X11('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X11('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X11('Beta', 0));
        Observer.Observe('name ExtS', U_EF_X11('ExtS', 0));
        Observer.Observe('name ExtE', U_EF_X11('ExtE', 0));
        Observer.Observe('name lower Alpha', U_EF_X11('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X11('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X11('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X11('0', 0));
        Observer.Observe('ordinal 1', U_EF_X11('1', 0));
        Observer.Observe('ordinal 50', U_EF_X11('50', 0));
        Observer.Observe('ordinal 20', U_EF_X11('20', 0));
        Observer.Observe('ordinal 51', U_EF_X11('51', 0));
        Observer.Observe('ordinal 99', U_EF_X11('99', 0));
        Observer.Observe('ordinal -1', U_EF_X11('-1', 0));
        Observer.Expect('empty', 'ok|50| |50');
        Observer.Expect('space', 'ok|50| |50');
        Observer.Expect('two spaces', 'ok|50| |50');
        Observer.Expect('tab', 'ok|50| |50');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|50| |50');
        Observer.Expect('name ExtE', 'ok|20|20|20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 50', 'ok|50| |50');
        Observer.Expect('ordinal 20', 'ok|20|20|20');
        Observer.Expect('ordinal 51', 'ok|51|51|51');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X11_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X11(Observer, 'empty', '', 0);
        S_EF_X11(Observer, 'space', ' ', 0);
        S_EF_X11(Observer, 'two spaces', '  ', 0);
        S_EF_X11(Observer, 'tab', Tab(), 0);
        S_EF_X11(Observer, 'xyz', 'xyz', 0);
        S_EF_X11(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X11(Observer, 'name Beta', 'Beta', 0);
        S_EF_X11(Observer, 'name ExtS', 'ExtS', 0);
        S_EF_X11(Observer, 'name ExtE', 'ExtE', 0);
        S_EF_X11(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X11(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X11(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X11(Observer, 'ordinal 0', '0', 0);
        S_EF_X11(Observer, 'ordinal 1', '1', 0);
        S_EF_X11(Observer, 'ordinal 50', '50', 0);
        S_EF_X11(Observer, 'ordinal 20', '20', 0);
        S_EF_X11(Observer, 'ordinal 51', '51', 0);
        S_EF_X11(Observer, 'ordinal 99', '99', 0);
        S_EF_X11(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|50| |50');
        Observer.Expect('space', 'ok|50| |50');
        Observer.Expect('two spaces', 'ok|50| |50');
        Observer.Expect('tab', 'ok|50| |50');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap, ,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|50| |50');
        Observer.Expect('name ExtE', 'ok|20|20|20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 50', 'ok|50| |50');
        Observer.Expect('ordinal 20', 'ok|20|20|20');
        Observer.Expect('ordinal 51', 'ok|51|51|51');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap, ,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X11_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X11('', 9));
        Observer.Observe('space', U_EF_X11(' ', 9));
        Observer.Observe('two spaces', U_EF_X11('  ', 9));
        Observer.Observe('tab', U_EF_X11(Tab(), 9));
        Observer.Observe('xyz', U_EF_X11('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X11('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X11('Beta', 9));
        Observer.Observe('name ExtS', U_EF_X11('ExtS', 9));
        Observer.Observe('name ExtE', U_EF_X11('ExtE', 9));
        Observer.Observe('name lower Alpha', U_EF_X11('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X11('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X11('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X11('0', 9));
        Observer.Observe('ordinal 1', U_EF_X11('1', 9));
        Observer.Observe('ordinal 50', U_EF_X11('50', 9));
        Observer.Observe('ordinal 20', U_EF_X11('20', 9));
        Observer.Observe('ordinal 51', U_EF_X11('51', 9));
        Observer.Observe('ordinal 99', U_EF_X11('99', 9));
        Observer.Observe('ordinal -1', U_EF_X11('-1', 9));
        Observer.Expect('empty', 'ok|50| |50');
        Observer.Expect('space', 'ok|50| |50');
        Observer.Expect('two spaces', 'ok|50| |50');
        Observer.Expect('tab', 'ok|50| |50');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|50| |50');
        Observer.Expect('name ExtE', 'ok|20|20|20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 50', 'ok|50| |50');
        Observer.Expect('ordinal 20', 'ok|20|20|20');
        Observer.Expect('ordinal 51', 'ok|51|51|51');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X11_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X11(Observer, 'empty', '', 9);
        S_EF_X11(Observer, 'space', ' ', 9);
        S_EF_X11(Observer, 'two spaces', '  ', 9);
        S_EF_X11(Observer, 'tab', Tab(), 9);
        S_EF_X11(Observer, 'xyz', 'xyz', 9);
        S_EF_X11(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X11(Observer, 'name Beta', 'Beta', 9);
        S_EF_X11(Observer, 'name ExtS', 'ExtS', 9);
        S_EF_X11(Observer, 'name ExtE', 'ExtE', 9);
        S_EF_X11(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X11(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X11(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X11(Observer, 'ordinal 0', '0', 9);
        S_EF_X11(Observer, 'ordinal 1', '1', 9);
        S_EF_X11(Observer, 'ordinal 50', '50', 9);
        S_EF_X11(Observer, 'ordinal 20', '20', 9);
        S_EF_X11(Observer, 'ordinal 51', '51', 9);
        S_EF_X11(Observer, 'ordinal 99', '99', 9);
        S_EF_X11(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|50| |50');
        Observer.Expect('space', 'ok|50| |50');
        Observer.Expect('two spaces', 'ok|50| |50');
        Observer.Expect('tab', 'ok|50| |50');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap, ,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|50| |50');
        Observer.Expect('name ExtE', 'ok|20|20|20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 50', 'ok|50| |50');
        Observer.Expect('ordinal 20', 'ok|20|20|20');
        Observer.Expect('ordinal 51', 'ok|51|51|51');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap, ,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    local procedure Start_EF_X12()
    begin
        Clear(Row);
        Row.EX12 := Row.EX12::Beta;
    end;

    local procedure U_EF_X12(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X12();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX12, Word, 9)
        else
            Ok := Evaluate(Row.EX12, Word);
        
        exit(Show(Ok, Row.EX12.AsInteger(), Format(Row.EX12), Format(Row.EX12, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X12(Word: Text; Fmt: Integer)
    begin
        Start_EF_X12();
        if Fmt = 9 then
            Evaluate(Row.EX12, Word, 9)
        else
            Evaluate(Row.EX12, Word);
    end;

    local procedure S_EF_X12(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X12(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX12.AsInteger(), Format(Row.EX12), Format(Row.EX12, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX12.AsInteger(), Format(Row.EX12), Format(Row.EX12, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X12_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X12('', 0));
        Observer.Observe('space', U_EF_X12(' ', 0));
        Observer.Observe('two spaces', U_EF_X12('  ', 0));
        Observer.Observe('tab', U_EF_X12(Tab(), 0));
        Observer.Observe('xyz', U_EF_X12('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X12('Alpha', 0));
        Observer.Observe('name Blank0', U_EF_X12('Blank0', 0));
        Observer.Observe('name Beta', U_EF_X12('Beta', 0));
        Observer.Observe('name ExtE', U_EF_X12('ExtE', 0));
        Observer.Observe('name lower Alpha', U_EF_X12('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X12('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X12('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X12('0', 0));
        Observer.Observe('ordinal 5', U_EF_X12('5', 0));
        Observer.Observe('ordinal 9', U_EF_X12('9', 0));
        Observer.Observe('ordinal 2', U_EF_X12('2', 0));
        Observer.Observe('ordinal 1', U_EF_X12('1', 0));
        Observer.Observe('ordinal 10', U_EF_X12('10', 0));
        Observer.Observe('ordinal 99', U_EF_X12('99', 0));
        Observer.Observe('ordinal -1', U_EF_X12('-1', 0));
        Observer.Expect('empty', 'ok|5| |5');
        Observer.Expect('space', 'ok|5| |5');
        Observer.Expect('two spaces', 'ok|5| |5');
        Observer.Expect('tab', 'ok|5| |5');
        Observer.Expect('xyz', 'rejected|9|Beta cap|9');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|5| |5');
        Observer.Expect('name Beta', 'ok|9|Beta cap|9');
        Observer.Expect('name ExtE', 'ok|2|2|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|9|Beta cap|9');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5| |5');
        Observer.Expect('ordinal 9', 'ok|9|Beta cap|9');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|9|Beta cap|9');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X12_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X12(Observer, 'empty', '', 0);
        S_EF_X12(Observer, 'space', ' ', 0);
        S_EF_X12(Observer, 'two spaces', '  ', 0);
        S_EF_X12(Observer, 'tab', Tab(), 0);
        S_EF_X12(Observer, 'xyz', 'xyz', 0);
        S_EF_X12(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X12(Observer, 'name Blank0', 'Blank0', 0);
        S_EF_X12(Observer, 'name Beta', 'Beta', 0);
        S_EF_X12(Observer, 'name ExtE', 'ExtE', 0);
        S_EF_X12(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X12(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X12(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X12(Observer, 'ordinal 0', '0', 0);
        S_EF_X12(Observer, 'ordinal 5', '5', 0);
        S_EF_X12(Observer, 'ordinal 9', '9', 0);
        S_EF_X12(Observer, 'ordinal 2', '2', 0);
        S_EF_X12(Observer, 'ordinal 1', '1', 0);
        S_EF_X12(Observer, 'ordinal 10', '10', 0);
        S_EF_X12(Observer, 'ordinal 99', '99', 0);
        S_EF_X12(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|5| |5');
        Observer.Expect('space', 'ok|5| |5');
        Observer.Expect('two spaces', 'ok|5| |5');
        Observer.Expect('tab', 'ok|5| |5');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap, ,Beta cap,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|9|Beta cap|9');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|5| |5');
        Observer.Expect('name Beta', 'ok|9|Beta cap|9');
        Observer.Expect('name ExtE', 'ok|2|2|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|9|Beta cap|9');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5| |5');
        Observer.Expect('ordinal 9', 'ok|9|Beta cap|9');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap, ,Beta cap,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|9|Beta cap|9');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X12_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X12('', 9));
        Observer.Observe('space', U_EF_X12(' ', 9));
        Observer.Observe('two spaces', U_EF_X12('  ', 9));
        Observer.Observe('tab', U_EF_X12(Tab(), 9));
        Observer.Observe('xyz', U_EF_X12('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X12('Alpha', 9));
        Observer.Observe('name Blank0', U_EF_X12('Blank0', 9));
        Observer.Observe('name Beta', U_EF_X12('Beta', 9));
        Observer.Observe('name ExtE', U_EF_X12('ExtE', 9));
        Observer.Observe('name lower Alpha', U_EF_X12('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X12('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X12('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X12('0', 9));
        Observer.Observe('ordinal 5', U_EF_X12('5', 9));
        Observer.Observe('ordinal 9', U_EF_X12('9', 9));
        Observer.Observe('ordinal 2', U_EF_X12('2', 9));
        Observer.Observe('ordinal 1', U_EF_X12('1', 9));
        Observer.Observe('ordinal 10', U_EF_X12('10', 9));
        Observer.Observe('ordinal 99', U_EF_X12('99', 9));
        Observer.Observe('ordinal -1', U_EF_X12('-1', 9));
        Observer.Expect('empty', 'ok|5| |5');
        Observer.Expect('space', 'ok|5| |5');
        Observer.Expect('two spaces', 'ok|5| |5');
        Observer.Expect('tab', 'ok|5| |5');
        Observer.Expect('xyz', 'rejected|9|Beta cap|9');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|5| |5');
        Observer.Expect('name Beta', 'ok|9|Beta cap|9');
        Observer.Expect('name ExtE', 'ok|2|2|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|9|Beta cap|9');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5| |5');
        Observer.Expect('ordinal 9', 'ok|9|Beta cap|9');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|9|Beta cap|9');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X12_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X12(Observer, 'empty', '', 9);
        S_EF_X12(Observer, 'space', ' ', 9);
        S_EF_X12(Observer, 'two spaces', '  ', 9);
        S_EF_X12(Observer, 'tab', Tab(), 9);
        S_EF_X12(Observer, 'xyz', 'xyz', 9);
        S_EF_X12(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X12(Observer, 'name Blank0', 'Blank0', 9);
        S_EF_X12(Observer, 'name Beta', 'Beta', 9);
        S_EF_X12(Observer, 'name ExtE', 'ExtE', 9);
        S_EF_X12(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X12(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X12(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X12(Observer, 'ordinal 0', '0', 9);
        S_EF_X12(Observer, 'ordinal 5', '5', 9);
        S_EF_X12(Observer, 'ordinal 9', '9', 9);
        S_EF_X12(Observer, 'ordinal 2', '2', 9);
        S_EF_X12(Observer, 'ordinal 1', '1', 9);
        S_EF_X12(Observer, 'ordinal 10', '10', 9);
        S_EF_X12(Observer, 'ordinal 99', '99', 9);
        S_EF_X12(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|5| |5');
        Observer.Expect('space', 'ok|5| |5');
        Observer.Expect('two spaces', 'ok|5| |5');
        Observer.Expect('tab', 'ok|5| |5');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap, ,Beta cap,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|9|Beta cap|9');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|5| |5');
        Observer.Expect('name Beta', 'ok|9|Beta cap|9');
        Observer.Expect('name ExtE', 'ok|2|2|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|9|Beta cap|9');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 5', 'ok|5| |5');
        Observer.Expect('ordinal 9', 'ok|9|Beta cap|9');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap, ,Beta cap,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|9|Beta cap|9');
        Observer.Verify();
    end;




    local procedure Start_EF_X1()
    begin
        Clear(Row);
        Row.EX1 := Row.EX1::Beta;
    end;

    local procedure U_EF_X1(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X1();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX1, Word, 9)
        else
            Ok := Evaluate(Row.EX1, Word);
        
        exit(Show(Ok, Row.EX1.AsInteger(), Format(Row.EX1), Format(Row.EX1, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X1(Word: Text; Fmt: Integer)
    begin
        Start_EF_X1();
        if Fmt = 9 then
            Evaluate(Row.EX1, Word, 9)
        else
            Evaluate(Row.EX1, Word);
    end;

    local procedure S_EF_X1(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X1(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX1.AsInteger(), Format(Row.EX1), Format(Row.EX1, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX1.AsInteger(), Format(Row.EX1), Format(Row.EX1, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X1_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X1('', 0));
        Observer.Observe('space', U_EF_X1(' ', 0));
        Observer.Observe('two spaces', U_EF_X1('  ', 0));
        Observer.Observe('tab', U_EF_X1(Tab(), 0));
        Observer.Observe('xyz', U_EF_X1('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X1('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X1('Beta', 0));
        Observer.Observe('name ExtE', U_EF_X1('ExtE', 0));
        Observer.Observe('name lower Alpha', U_EF_X1('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X1('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X1('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X1('0', 0));
        Observer.Observe('ordinal 1', U_EF_X1('1', 0));
        Observer.Observe('ordinal 10', U_EF_X1('10', 0));
        Observer.Observe('ordinal 11', U_EF_X1('11', 0));
        Observer.Observe('ordinal 99', U_EF_X1('99', 0));
        Observer.Observe('ordinal -1', U_EF_X1('-1', 0));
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
    procedure OEM_EF_X1_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X1(Observer, 'empty', '', 0);
        S_EF_X1(Observer, 'space', ' ', 0);
        S_EF_X1(Observer, 'two spaces', '  ', 0);
        S_EF_X1(Observer, 'tab', Tab(), 0);
        S_EF_X1(Observer, 'xyz', 'xyz', 0);
        S_EF_X1(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X1(Observer, 'name Beta', 'Beta', 0);
        S_EF_X1(Observer, 'name ExtE', 'ExtE', 0);
        S_EF_X1(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X1(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X1(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X1(Observer, 'ordinal 0', '0', 0);
        S_EF_X1(Observer, 'ordinal 1', '1', 0);
        S_EF_X1(Observer, 'ordinal 10', '10', 0);
        S_EF_X1(Observer, 'ordinal 11', '11', 0);
        S_EF_X1(Observer, 'ordinal 99', '99', 0);
        S_EF_X1(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_EF_X1_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X1('', 9));
        Observer.Observe('space', U_EF_X1(' ', 9));
        Observer.Observe('two spaces', U_EF_X1('  ', 9));
        Observer.Observe('tab', U_EF_X1(Tab(), 9));
        Observer.Observe('xyz', U_EF_X1('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X1('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X1('Beta', 9));
        Observer.Observe('name ExtE', U_EF_X1('ExtE', 9));
        Observer.Observe('name lower Alpha', U_EF_X1('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X1('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X1('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X1('0', 9));
        Observer.Observe('ordinal 1', U_EF_X1('1', 9));
        Observer.Observe('ordinal 10', U_EF_X1('10', 9));
        Observer.Observe('ordinal 11', U_EF_X1('11', 9));
        Observer.Observe('ordinal 99', U_EF_X1('99', 9));
        Observer.Observe('ordinal -1', U_EF_X1('-1', 9));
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
    procedure OEM_EF_X1_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X1(Observer, 'empty', '', 9);
        S_EF_X1(Observer, 'space', ' ', 9);
        S_EF_X1(Observer, 'two spaces', '  ', 9);
        S_EF_X1(Observer, 'tab', Tab(), 9);
        S_EF_X1(Observer, 'xyz', 'xyz', 9);
        S_EF_X1(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X1(Observer, 'name Beta', 'Beta', 9);
        S_EF_X1(Observer, 'name ExtE', 'ExtE', 9);
        S_EF_X1(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X1(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X1(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X1(Observer, 'ordinal 0', '0', 9);
        S_EF_X1(Observer, 'ordinal 1', '1', 9);
        S_EF_X1(Observer, 'ordinal 10', '10', 9);
        S_EF_X1(Observer, 'ordinal 11', '11', 9);
        S_EF_X1(Observer, 'ordinal 99', '99', 9);
        S_EF_X1(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_EF_X2()
    begin
        Clear(Row);
        Row.EX2 := Row.EX2::Beta;
    end;

    local procedure U_EF_X2(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X2();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX2, Word, 9)
        else
            Ok := Evaluate(Row.EX2, Word);
        
        exit(Show(Ok, Row.EX2.AsInteger(), Format(Row.EX2), Format(Row.EX2, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X2(Word: Text; Fmt: Integer)
    begin
        Start_EF_X2();
        if Fmt = 9 then
            Evaluate(Row.EX2, Word, 9)
        else
            Evaluate(Row.EX2, Word);
    end;

    local procedure S_EF_X2(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X2(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX2.AsInteger(), Format(Row.EX2), Format(Row.EX2, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX2.AsInteger(), Format(Row.EX2), Format(Row.EX2, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X2_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X2('', 0));
        Observer.Observe('space', U_EF_X2(' ', 0));
        Observer.Observe('two spaces', U_EF_X2('  ', 0));
        Observer.Observe('tab', U_EF_X2(Tab(), 0));
        Observer.Observe('xyz', U_EF_X2('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X2('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X2('Beta', 0));
        Observer.Observe('name ExtS', U_EF_X2('ExtS', 0));
        Observer.Observe('name lower Alpha', U_EF_X2('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X2('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X2('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X2('0', 0));
        Observer.Observe('ordinal 1', U_EF_X2('1', 0));
        Observer.Observe('ordinal 10', U_EF_X2('10', 0));
        Observer.Observe('ordinal 11', U_EF_X2('11', 0));
        Observer.Observe('ordinal 99', U_EF_X2('99', 0));
        Observer.Observe('ordinal -1', U_EF_X2('-1', 0));
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X2_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X2(Observer, 'empty', '', 0);
        S_EF_X2(Observer, 'space', ' ', 0);
        S_EF_X2(Observer, 'two spaces', '  ', 0);
        S_EF_X2(Observer, 'tab', Tab(), 0);
        S_EF_X2(Observer, 'xyz', 'xyz', 0);
        S_EF_X2(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X2(Observer, 'name Beta', 'Beta', 0);
        S_EF_X2(Observer, 'name ExtS', 'ExtS', 0);
        S_EF_X2(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X2(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X2(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X2(Observer, 'ordinal 0', '0', 0);
        S_EF_X2(Observer, 'ordinal 1', '1', 0);
        S_EF_X2(Observer, 'ordinal 10', '10', 0);
        S_EF_X2(Observer, 'ordinal 11', '11', 0);
        S_EF_X2(Observer, 'ordinal 99', '99', 0);
        S_EF_X2(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X2_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X2('', 9));
        Observer.Observe('space', U_EF_X2(' ', 9));
        Observer.Observe('two spaces', U_EF_X2('  ', 9));
        Observer.Observe('tab', U_EF_X2(Tab(), 9));
        Observer.Observe('xyz', U_EF_X2('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X2('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X2('Beta', 9));
        Observer.Observe('name ExtS', U_EF_X2('ExtS', 9));
        Observer.Observe('name lower Alpha', U_EF_X2('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X2('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X2('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X2('0', 9));
        Observer.Observe('ordinal 1', U_EF_X2('1', 9));
        Observer.Observe('ordinal 10', U_EF_X2('10', 9));
        Observer.Observe('ordinal 11', U_EF_X2('11', 9));
        Observer.Observe('ordinal 99', U_EF_X2('99', 9));
        Observer.Observe('ordinal -1', U_EF_X2('-1', 9));
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X2_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X2(Observer, 'empty', '', 9);
        S_EF_X2(Observer, 'space', ' ', 9);
        S_EF_X2(Observer, 'two spaces', '  ', 9);
        S_EF_X2(Observer, 'tab', Tab(), 9);
        S_EF_X2(Observer, 'xyz', 'xyz', 9);
        S_EF_X2(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X2(Observer, 'name Beta', 'Beta', 9);
        S_EF_X2(Observer, 'name ExtS', 'ExtS', 9);
        S_EF_X2(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X2(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X2(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X2(Observer, 'ordinal 0', '0', 9);
        S_EF_X2(Observer, 'ordinal 1', '1', 9);
        S_EF_X2(Observer, 'ordinal 10', '10', 9);
        S_EF_X2(Observer, 'ordinal 11', '11', 9);
        S_EF_X2(Observer, 'ordinal 99', '99', 9);
        S_EF_X2(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    local procedure Start_EF_X3()
    begin
        Clear(Row);
        Row.EX3 := Row.EX3::Beta;
    end;

    local procedure U_EF_X3(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X3();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX3, Word, 9)
        else
            Ok := Evaluate(Row.EX3, Word);
        
        exit(Show(Ok, Row.EX3.AsInteger(), Format(Row.EX3), Format(Row.EX3, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X3(Word: Text; Fmt: Integer)
    begin
        Start_EF_X3();
        if Fmt = 9 then
            Evaluate(Row.EX3, Word, 9)
        else
            Evaluate(Row.EX3, Word);
    end;

    local procedure S_EF_X3(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X3(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX3.AsInteger(), Format(Row.EX3), Format(Row.EX3, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX3.AsInteger(), Format(Row.EX3), Format(Row.EX3, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X3_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X3('', 0));
        Observer.Observe('space', U_EF_X3(' ', 0));
        Observer.Observe('two spaces', U_EF_X3('  ', 0));
        Observer.Observe('tab', U_EF_X3(Tab(), 0));
        Observer.Observe('xyz', U_EF_X3('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X3('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X3('Beta', 0));
        Observer.Observe('name ExtE', U_EF_X3('ExtE', 0));
        Observer.Observe('name ExtS', U_EF_X3('ExtS', 0));
        Observer.Observe('name lower Alpha', U_EF_X3('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X3('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X3('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X3('0', 0));
        Observer.Observe('ordinal 1', U_EF_X3('1', 0));
        Observer.Observe('ordinal 10', U_EF_X3('10', 0));
        Observer.Observe('ordinal 20', U_EF_X3('20', 0));
        Observer.Observe('ordinal 21', U_EF_X3('21', 0));
        Observer.Observe('ordinal 99', U_EF_X3('99', 0));
        Observer.Observe('ordinal -1', U_EF_X3('-1', 0));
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
    procedure OEM_EF_X3_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X3(Observer, 'empty', '', 0);
        S_EF_X3(Observer, 'space', ' ', 0);
        S_EF_X3(Observer, 'two spaces', '  ', 0);
        S_EF_X3(Observer, 'tab', Tab(), 0);
        S_EF_X3(Observer, 'xyz', 'xyz', 0);
        S_EF_X3(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X3(Observer, 'name Beta', 'Beta', 0);
        S_EF_X3(Observer, 'name ExtE', 'ExtE', 0);
        S_EF_X3(Observer, 'name ExtS', 'ExtS', 0);
        S_EF_X3(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X3(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X3(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X3(Observer, 'ordinal 0', '0', 0);
        S_EF_X3(Observer, 'ordinal 1', '1', 0);
        S_EF_X3(Observer, 'ordinal 10', '10', 0);
        S_EF_X3(Observer, 'ordinal 20', '20', 0);
        S_EF_X3(Observer, 'ordinal 21', '21', 0);
        S_EF_X3(Observer, 'ordinal 99', '99', 0);
        S_EF_X3(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_EF_X3_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X3('', 9));
        Observer.Observe('space', U_EF_X3(' ', 9));
        Observer.Observe('two spaces', U_EF_X3('  ', 9));
        Observer.Observe('tab', U_EF_X3(Tab(), 9));
        Observer.Observe('xyz', U_EF_X3('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X3('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X3('Beta', 9));
        Observer.Observe('name ExtE', U_EF_X3('ExtE', 9));
        Observer.Observe('name ExtS', U_EF_X3('ExtS', 9));
        Observer.Observe('name lower Alpha', U_EF_X3('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X3('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X3('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X3('0', 9));
        Observer.Observe('ordinal 1', U_EF_X3('1', 9));
        Observer.Observe('ordinal 10', U_EF_X3('10', 9));
        Observer.Observe('ordinal 20', U_EF_X3('20', 9));
        Observer.Observe('ordinal 21', U_EF_X3('21', 9));
        Observer.Observe('ordinal 99', U_EF_X3('99', 9));
        Observer.Observe('ordinal -1', U_EF_X3('-1', 9));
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
    procedure OEM_EF_X3_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X3(Observer, 'empty', '', 9);
        S_EF_X3(Observer, 'space', ' ', 9);
        S_EF_X3(Observer, 'two spaces', '  ', 9);
        S_EF_X3(Observer, 'tab', Tab(), 9);
        S_EF_X3(Observer, 'xyz', 'xyz', 9);
        S_EF_X3(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X3(Observer, 'name Beta', 'Beta', 9);
        S_EF_X3(Observer, 'name ExtE', 'ExtE', 9);
        S_EF_X3(Observer, 'name ExtS', 'ExtS', 9);
        S_EF_X3(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X3(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X3(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X3(Observer, 'ordinal 0', '0', 9);
        S_EF_X3(Observer, 'ordinal 1', '1', 9);
        S_EF_X3(Observer, 'ordinal 10', '10', 9);
        S_EF_X3(Observer, 'ordinal 20', '20', 9);
        S_EF_X3(Observer, 'ordinal 21', '21', 9);
        S_EF_X3(Observer, 'ordinal 99', '99', 9);
        S_EF_X3(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_EF_X4()
    begin
        Clear(Row);
        Row.EX4 := Row.EX4::Beta;
    end;

    local procedure U_EF_X4(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X4();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX4, Word, 9)
        else
            Ok := Evaluate(Row.EX4, Word);
        
        exit(Show(Ok, Row.EX4.AsInteger(), Format(Row.EX4), Format(Row.EX4, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X4(Word: Text; Fmt: Integer)
    begin
        Start_EF_X4();
        if Fmt = 9 then
            Evaluate(Row.EX4, Word, 9)
        else
            Evaluate(Row.EX4, Word);
    end;

    local procedure S_EF_X4(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X4(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX4.AsInteger(), Format(Row.EX4), Format(Row.EX4, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX4.AsInteger(), Format(Row.EX4), Format(Row.EX4, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X4_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X4('', 0));
        Observer.Observe('space', U_EF_X4(' ', 0));
        Observer.Observe('two spaces', U_EF_X4('  ', 0));
        Observer.Observe('tab', U_EF_X4(Tab(), 0));
        Observer.Observe('xyz', U_EF_X4('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X4('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X4('Beta', 0));
        Observer.Observe('name ExtS', U_EF_X4('ExtS', 0));
        Observer.Observe('name ExtE', U_EF_X4('ExtE', 0));
        Observer.Observe('name lower Alpha', U_EF_X4('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X4('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X4('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X4('0', 0));
        Observer.Observe('ordinal 1', U_EF_X4('1', 0));
        Observer.Observe('ordinal 10', U_EF_X4('10', 0));
        Observer.Observe('ordinal 20', U_EF_X4('20', 0));
        Observer.Observe('ordinal 21', U_EF_X4('21', 0));
        Observer.Observe('ordinal 99', U_EF_X4('99', 0));
        Observer.Observe('ordinal -1', U_EF_X4('-1', 0));
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name ExtE', 'ok|20|20|20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 20', 'ok|20|20|20');
        Observer.Expect('ordinal 21', 'ok|21|21|21');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X4_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X4(Observer, 'empty', '', 0);
        S_EF_X4(Observer, 'space', ' ', 0);
        S_EF_X4(Observer, 'two spaces', '  ', 0);
        S_EF_X4(Observer, 'tab', Tab(), 0);
        S_EF_X4(Observer, 'xyz', 'xyz', 0);
        S_EF_X4(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X4(Observer, 'name Beta', 'Beta', 0);
        S_EF_X4(Observer, 'name ExtS', 'ExtS', 0);
        S_EF_X4(Observer, 'name ExtE', 'ExtE', 0);
        S_EF_X4(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X4(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X4(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X4(Observer, 'ordinal 0', '0', 0);
        S_EF_X4(Observer, 'ordinal 1', '1', 0);
        S_EF_X4(Observer, 'ordinal 10', '10', 0);
        S_EF_X4(Observer, 'ordinal 20', '20', 0);
        S_EF_X4(Observer, 'ordinal 21', '21', 0);
        S_EF_X4(Observer, 'ordinal 99', '99', 0);
        S_EF_X4(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap, ,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name ExtE', 'ok|20|20|20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 20', 'ok|20|20|20');
        Observer.Expect('ordinal 21', 'ok|21|21|21');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap, ,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X4_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X4('', 9));
        Observer.Observe('space', U_EF_X4(' ', 9));
        Observer.Observe('two spaces', U_EF_X4('  ', 9));
        Observer.Observe('tab', U_EF_X4(Tab(), 9));
        Observer.Observe('xyz', U_EF_X4('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X4('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X4('Beta', 9));
        Observer.Observe('name ExtS', U_EF_X4('ExtS', 9));
        Observer.Observe('name ExtE', U_EF_X4('ExtE', 9));
        Observer.Observe('name lower Alpha', U_EF_X4('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X4('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X4('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X4('0', 9));
        Observer.Observe('ordinal 1', U_EF_X4('1', 9));
        Observer.Observe('ordinal 10', U_EF_X4('10', 9));
        Observer.Observe('ordinal 20', U_EF_X4('20', 9));
        Observer.Observe('ordinal 21', U_EF_X4('21', 9));
        Observer.Observe('ordinal 99', U_EF_X4('99', 9));
        Observer.Observe('ordinal -1', U_EF_X4('-1', 9));
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name ExtE', 'ok|20|20|20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 20', 'ok|20|20|20');
        Observer.Expect('ordinal 21', 'ok|21|21|21');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X4_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X4(Observer, 'empty', '', 9);
        S_EF_X4(Observer, 'space', ' ', 9);
        S_EF_X4(Observer, 'two spaces', '  ', 9);
        S_EF_X4(Observer, 'tab', Tab(), 9);
        S_EF_X4(Observer, 'xyz', 'xyz', 9);
        S_EF_X4(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X4(Observer, 'name Beta', 'Beta', 9);
        S_EF_X4(Observer, 'name ExtS', 'ExtS', 9);
        S_EF_X4(Observer, 'name ExtE', 'ExtE', 9);
        S_EF_X4(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X4(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X4(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X4(Observer, 'ordinal 0', '0', 9);
        S_EF_X4(Observer, 'ordinal 1', '1', 9);
        S_EF_X4(Observer, 'ordinal 10', '10', 9);
        S_EF_X4(Observer, 'ordinal 20', '20', 9);
        S_EF_X4(Observer, 'ordinal 21', '21', 9);
        S_EF_X4(Observer, 'ordinal 99', '99', 9);
        S_EF_X4(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|10| |10');
        Observer.Expect('space', 'ok|10| |10');
        Observer.Expect('two spaces', 'ok|10| |10');
        Observer.Expect('tab', 'ok|10| |10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap, ,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name ExtE', 'ok|20|20|20');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 20', 'ok|20|20|20');
        Observer.Expect('ordinal 21', 'ok|21|21|21');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap, ,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    local procedure Start_EF_X5()
    begin
        Clear(Row);
        Row.EX5 := Row.EX5::Beta;
    end;

    local procedure U_EF_X5(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X5();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX5, Word, 9)
        else
            Ok := Evaluate(Row.EX5, Word);
        
        exit(Show(Ok, Row.EX5.AsInteger(), Format(Row.EX5), Format(Row.EX5, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X5(Word: Text; Fmt: Integer)
    begin
        Start_EF_X5();
        if Fmt = 9 then
            Evaluate(Row.EX5, Word, 9)
        else
            Evaluate(Row.EX5, Word);
    end;

    local procedure S_EF_X5(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X5(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX5.AsInteger(), Format(Row.EX5), Format(Row.EX5, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX5.AsInteger(), Format(Row.EX5), Format(Row.EX5, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X5_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X5('', 0));
        Observer.Observe('space', U_EF_X5(' ', 0));
        Observer.Observe('two spaces', U_EF_X5('  ', 0));
        Observer.Observe('tab', U_EF_X5(Tab(), 0));
        Observer.Observe('xyz', U_EF_X5('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X5('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X5('Beta', 0));
        Observer.Observe('name ExtE1', U_EF_X5('ExtE1', 0));
        Observer.Observe('name ExtS1', U_EF_X5('ExtS1', 0));
        Observer.Observe('name ExtE2', U_EF_X5('ExtE2', 0));
        Observer.Observe('name ExtS2', U_EF_X5('ExtS2', 0));
        Observer.Observe('name lower Alpha', U_EF_X5('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X5('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X5('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X5('0', 0));
        Observer.Observe('ordinal 1', U_EF_X5('1', 0));
        Observer.Observe('ordinal 10', U_EF_X5('10', 0));
        Observer.Observe('ordinal 20', U_EF_X5('20', 0));
        Observer.Observe('ordinal 30', U_EF_X5('30', 0));
        Observer.Observe('ordinal 40', U_EF_X5('40', 0));
        Observer.Observe('ordinal 41', U_EF_X5('41', 0));
        Observer.Observe('ordinal 99', U_EF_X5('99', 0));
        Observer.Observe('ordinal -1', U_EF_X5('-1', 0));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE1', 'ok|10|10|10');
        Observer.Expect('name ExtS1', 'ok|20| |20');
        Observer.Expect('name ExtE2', 'ok|30|30|30');
        Observer.Expect('name ExtS2', 'ok|40| |40');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 30', 'ok|30|30|30');
        Observer.Expect('ordinal 40', 'ok|40| |40');
        Observer.Expect('ordinal 41', 'ok|41|41|41');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X5_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X5(Observer, 'empty', '', 0);
        S_EF_X5(Observer, 'space', ' ', 0);
        S_EF_X5(Observer, 'two spaces', '  ', 0);
        S_EF_X5(Observer, 'tab', Tab(), 0);
        S_EF_X5(Observer, 'xyz', 'xyz', 0);
        S_EF_X5(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X5(Observer, 'name Beta', 'Beta', 0);
        S_EF_X5(Observer, 'name ExtE1', 'ExtE1', 0);
        S_EF_X5(Observer, 'name ExtS1', 'ExtS1', 0);
        S_EF_X5(Observer, 'name ExtE2', 'ExtE2', 0);
        S_EF_X5(Observer, 'name ExtS2', 'ExtS2', 0);
        S_EF_X5(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X5(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X5(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X5(Observer, 'ordinal 0', '0', 0);
        S_EF_X5(Observer, 'ordinal 1', '1', 0);
        S_EF_X5(Observer, 'ordinal 10', '10', 0);
        S_EF_X5(Observer, 'ordinal 20', '20', 0);
        S_EF_X5(Observer, 'ordinal 30', '30', 0);
        S_EF_X5(Observer, 'ordinal 40', '40', 0);
        S_EF_X5(Observer, 'ordinal 41', '41', 0);
        S_EF_X5(Observer, 'ordinal 99', '99', 0);
        S_EF_X5(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,, ,, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE1', 'ok|10|10|10');
        Observer.Expect('name ExtS1', 'ok|20| |20');
        Observer.Expect('name ExtE2', 'ok|30|30|30');
        Observer.Expect('name ExtS2', 'ok|40| |40');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 30', 'ok|30|30|30');
        Observer.Expect('ordinal 40', 'ok|40| |40');
        Observer.Expect('ordinal 41', 'ok|41|41|41');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,, ,, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X5_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X5('', 9));
        Observer.Observe('space', U_EF_X5(' ', 9));
        Observer.Observe('two spaces', U_EF_X5('  ', 9));
        Observer.Observe('tab', U_EF_X5(Tab(), 9));
        Observer.Observe('xyz', U_EF_X5('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X5('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X5('Beta', 9));
        Observer.Observe('name ExtE1', U_EF_X5('ExtE1', 9));
        Observer.Observe('name ExtS1', U_EF_X5('ExtS1', 9));
        Observer.Observe('name ExtE2', U_EF_X5('ExtE2', 9));
        Observer.Observe('name ExtS2', U_EF_X5('ExtS2', 9));
        Observer.Observe('name lower Alpha', U_EF_X5('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X5('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X5('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X5('0', 9));
        Observer.Observe('ordinal 1', U_EF_X5('1', 9));
        Observer.Observe('ordinal 10', U_EF_X5('10', 9));
        Observer.Observe('ordinal 20', U_EF_X5('20', 9));
        Observer.Observe('ordinal 30', U_EF_X5('30', 9));
        Observer.Observe('ordinal 40', U_EF_X5('40', 9));
        Observer.Observe('ordinal 41', U_EF_X5('41', 9));
        Observer.Observe('ordinal 99', U_EF_X5('99', 9));
        Observer.Observe('ordinal -1', U_EF_X5('-1', 9));
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE1', 'ok|10|10|10');
        Observer.Expect('name ExtS1', 'ok|20| |20');
        Observer.Expect('name ExtE2', 'ok|30|30|30');
        Observer.Expect('name ExtS2', 'ok|40| |40');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 30', 'ok|30|30|30');
        Observer.Expect('ordinal 40', 'ok|40| |40');
        Observer.Expect('ordinal 41', 'ok|41|41|41');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X5_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X5(Observer, 'empty', '', 9);
        S_EF_X5(Observer, 'space', ' ', 9);
        S_EF_X5(Observer, 'two spaces', '  ', 9);
        S_EF_X5(Observer, 'tab', Tab(), 9);
        S_EF_X5(Observer, 'xyz', 'xyz', 9);
        S_EF_X5(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X5(Observer, 'name Beta', 'Beta', 9);
        S_EF_X5(Observer, 'name ExtE1', 'ExtE1', 9);
        S_EF_X5(Observer, 'name ExtS1', 'ExtS1', 9);
        S_EF_X5(Observer, 'name ExtE2', 'ExtE2', 9);
        S_EF_X5(Observer, 'name ExtS2', 'ExtS2', 9);
        S_EF_X5(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X5(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X5(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X5(Observer, 'ordinal 0', '0', 9);
        S_EF_X5(Observer, 'ordinal 1', '1', 9);
        S_EF_X5(Observer, 'ordinal 10', '10', 9);
        S_EF_X5(Observer, 'ordinal 20', '20', 9);
        S_EF_X5(Observer, 'ordinal 30', '30', 9);
        S_EF_X5(Observer, 'ordinal 40', '40', 9);
        S_EF_X5(Observer, 'ordinal 41', '41', 9);
        S_EF_X5(Observer, 'ordinal 99', '99', 9);
        S_EF_X5(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|10|10|10');
        Observer.Expect('space', 'ok|10|10|10');
        Observer.Expect('two spaces', 'ok|10|10|10');
        Observer.Expect('tab', 'ok|10|10|10');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,, ,, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtE1', 'ok|10|10|10');
        Observer.Expect('name ExtS1', 'ok|20| |20');
        Observer.Expect('name ExtE2', 'ok|30|30|30');
        Observer.Expect('name ExtS2', 'ok|40| |40');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 20', 'ok|20| |20');
        Observer.Expect('ordinal 30', 'ok|30|30|30');
        Observer.Expect('ordinal 40', 'ok|40| |40');
        Observer.Expect('ordinal 41', 'ok|41|41|41');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,, ,, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    local procedure Start_EF_X6()
    begin
        Clear(Row);
        Row.EX6 := Row.EX6::Beta;
    end;

    local procedure U_EF_X6(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X6();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX6, Word, 9)
        else
            Ok := Evaluate(Row.EX6, Word);
        
        exit(Show(Ok, Row.EX6.AsInteger(), Format(Row.EX6), Format(Row.EX6, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X6(Word: Text; Fmt: Integer)
    begin
        Start_EF_X6();
        if Fmt = 9 then
            Evaluate(Row.EX6, Word, 9)
        else
            Evaluate(Row.EX6, Word);
    end;

    local procedure S_EF_X6(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X6(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX6.AsInteger(), Format(Row.EX6), Format(Row.EX6, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX6.AsInteger(), Format(Row.EX6), Format(Row.EX6, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X6_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X6('', 0));
        Observer.Observe('space', U_EF_X6(' ', 0));
        Observer.Observe('two spaces', U_EF_X6('  ', 0));
        Observer.Observe('tab', U_EF_X6(Tab(), 0));
        Observer.Observe('xyz', U_EF_X6('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X6('Alpha', 0));
        Observer.Observe('name Blank0', U_EF_X6('Blank0', 0));
        Observer.Observe('name Beta', U_EF_X6('Beta', 0));
        Observer.Observe('name ExtE', U_EF_X6('ExtE', 0));
        Observer.Observe('name lower Alpha', U_EF_X6('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X6('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X6('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X6('0', 0));
        Observer.Observe('ordinal 1', U_EF_X6('1', 0));
        Observer.Observe('ordinal 2', U_EF_X6('2', 0));
        Observer.Observe('ordinal 10', U_EF_X6('10', 0));
        Observer.Observe('ordinal 11', U_EF_X6('11', 0));
        Observer.Observe('ordinal 99', U_EF_X6('99', 0));
        Observer.Observe('ordinal -1', U_EF_X6('-1', 0));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|1| |1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X6_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X6(Observer, 'empty', '', 0);
        S_EF_X6(Observer, 'space', ' ', 0);
        S_EF_X6(Observer, 'two spaces', '  ', 0);
        S_EF_X6(Observer, 'tab', Tab(), 0);
        S_EF_X6(Observer, 'xyz', 'xyz', 0);
        S_EF_X6(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X6(Observer, 'name Blank0', 'Blank0', 0);
        S_EF_X6(Observer, 'name Beta', 'Beta', 0);
        S_EF_X6(Observer, 'name ExtE', 'ExtE', 0);
        S_EF_X6(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X6(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X6(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X6(Observer, 'ordinal 0', '0', 0);
        S_EF_X6(Observer, 'ordinal 1', '1', 0);
        S_EF_X6(Observer, 'ordinal 2', '2', 0);
        S_EF_X6(Observer, 'ordinal 10', '10', 0);
        S_EF_X6(Observer, 'ordinal 11', '11', 0);
        S_EF_X6(Observer, 'ordinal 99', '99', 0);
        S_EF_X6(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap, ,Beta cap,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|1| |1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap, ,Beta cap,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X6_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X6('', 9));
        Observer.Observe('space', U_EF_X6(' ', 9));
        Observer.Observe('two spaces', U_EF_X6('  ', 9));
        Observer.Observe('tab', U_EF_X6(Tab(), 9));
        Observer.Observe('xyz', U_EF_X6('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X6('Alpha', 9));
        Observer.Observe('name Blank0', U_EF_X6('Blank0', 9));
        Observer.Observe('name Beta', U_EF_X6('Beta', 9));
        Observer.Observe('name ExtE', U_EF_X6('ExtE', 9));
        Observer.Observe('name lower Alpha', U_EF_X6('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X6('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X6('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X6('0', 9));
        Observer.Observe('ordinal 1', U_EF_X6('1', 9));
        Observer.Observe('ordinal 2', U_EF_X6('2', 9));
        Observer.Observe('ordinal 10', U_EF_X6('10', 9));
        Observer.Observe('ordinal 11', U_EF_X6('11', 9));
        Observer.Observe('ordinal 99', U_EF_X6('99', 9));
        Observer.Observe('ordinal -1', U_EF_X6('-1', 9));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|1| |1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X6_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X6(Observer, 'empty', '', 9);
        S_EF_X6(Observer, 'space', ' ', 9);
        S_EF_X6(Observer, 'two spaces', '  ', 9);
        S_EF_X6(Observer, 'tab', Tab(), 9);
        S_EF_X6(Observer, 'xyz', 'xyz', 9);
        S_EF_X6(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X6(Observer, 'name Blank0', 'Blank0', 9);
        S_EF_X6(Observer, 'name Beta', 'Beta', 9);
        S_EF_X6(Observer, 'name ExtE', 'ExtE', 9);
        S_EF_X6(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X6(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X6(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X6(Observer, 'ordinal 0', '0', 9);
        S_EF_X6(Observer, 'ordinal 1', '1', 9);
        S_EF_X6(Observer, 'ordinal 2', '2', 9);
        S_EF_X6(Observer, 'ordinal 10', '10', 9);
        S_EF_X6(Observer, 'ordinal 11', '11', 9);
        S_EF_X6(Observer, 'ordinal 99', '99', 9);
        S_EF_X6(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap, ,Beta cap,');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|1| |1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name ExtE', 'ok|10|10|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1| |1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 10', 'ok|10|10|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap, ,Beta cap,');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;




    local procedure Start_EF_X7()
    begin
        Clear(Row);
        Row.EX7 := Row.EX7::Beta;
    end;

    local procedure U_EF_X7(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X7();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX7, Word, 9)
        else
            Ok := Evaluate(Row.EX7, Word);
        
        exit(Show(Ok, Row.EX7.AsInteger(), Format(Row.EX7), Format(Row.EX7, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X7(Word: Text; Fmt: Integer)
    begin
        Start_EF_X7();
        if Fmt = 9 then
            Evaluate(Row.EX7, Word, 9)
        else
            Evaluate(Row.EX7, Word);
    end;

    local procedure S_EF_X7(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X7(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX7.AsInteger(), Format(Row.EX7), Format(Row.EX7, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX7.AsInteger(), Format(Row.EX7), Format(Row.EX7, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X7_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X7('', 0));
        Observer.Observe('space', U_EF_X7(' ', 0));
        Observer.Observe('two spaces', U_EF_X7('  ', 0));
        Observer.Observe('tab', U_EF_X7(Tab(), 0));
        Observer.Observe('xyz', U_EF_X7('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X7('Alpha', 0));
        Observer.Observe('name Blank0', U_EF_X7('Blank0', 0));
        Observer.Observe('name Beta', U_EF_X7('Beta', 0));
        Observer.Observe('name ExtS', U_EF_X7('ExtS', 0));
        Observer.Observe('name lower Alpha', U_EF_X7('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X7('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X7('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X7('0', 0));
        Observer.Observe('ordinal 1', U_EF_X7('1', 0));
        Observer.Observe('ordinal 2', U_EF_X7('2', 0));
        Observer.Observe('ordinal 10', U_EF_X7('10', 0));
        Observer.Observe('ordinal 11', U_EF_X7('11', 0));
        Observer.Observe('ordinal 99', U_EF_X7('99', 0));
        Observer.Observe('ordinal -1', U_EF_X7('-1', 0));
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|1|1|1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X7_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X7(Observer, 'empty', '', 0);
        S_EF_X7(Observer, 'space', ' ', 0);
        S_EF_X7(Observer, 'two spaces', '  ', 0);
        S_EF_X7(Observer, 'tab', Tab(), 0);
        S_EF_X7(Observer, 'xyz', 'xyz', 0);
        S_EF_X7(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X7(Observer, 'name Blank0', 'Blank0', 0);
        S_EF_X7(Observer, 'name Beta', 'Beta', 0);
        S_EF_X7(Observer, 'name ExtS', 'ExtS', 0);
        S_EF_X7(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X7(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X7(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X7(Observer, 'ordinal 0', '0', 0);
        S_EF_X7(Observer, 'ordinal 1', '1', 0);
        S_EF_X7(Observer, 'ordinal 2', '2', 0);
        S_EF_X7(Observer, 'ordinal 10', '10', 0);
        S_EF_X7(Observer, 'ordinal 11', '11', 0);
        S_EF_X7(Observer, 'ordinal 99', '99', 0);
        S_EF_X7(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,,Beta cap, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|1|1|1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,,Beta cap, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X7_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X7('', 9));
        Observer.Observe('space', U_EF_X7(' ', 9));
        Observer.Observe('two spaces', U_EF_X7('  ', 9));
        Observer.Observe('tab', U_EF_X7(Tab(), 9));
        Observer.Observe('xyz', U_EF_X7('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X7('Alpha', 9));
        Observer.Observe('name Blank0', U_EF_X7('Blank0', 9));
        Observer.Observe('name Beta', U_EF_X7('Beta', 9));
        Observer.Observe('name ExtS', U_EF_X7('ExtS', 9));
        Observer.Observe('name lower Alpha', U_EF_X7('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X7('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X7('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X7('0', 9));
        Observer.Observe('ordinal 1', U_EF_X7('1', 9));
        Observer.Observe('ordinal 2', U_EF_X7('2', 9));
        Observer.Observe('ordinal 10', U_EF_X7('10', 9));
        Observer.Observe('ordinal 11', U_EF_X7('11', 9));
        Observer.Observe('ordinal 99', U_EF_X7('99', 9));
        Observer.Observe('ordinal -1', U_EF_X7('-1', 9));
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|1|1|1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X7_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X7(Observer, 'empty', '', 9);
        S_EF_X7(Observer, 'space', ' ', 9);
        S_EF_X7(Observer, 'two spaces', '  ', 9);
        S_EF_X7(Observer, 'tab', Tab(), 9);
        S_EF_X7(Observer, 'xyz', 'xyz', 9);
        S_EF_X7(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X7(Observer, 'name Blank0', 'Blank0', 9);
        S_EF_X7(Observer, 'name Beta', 'Beta', 9);
        S_EF_X7(Observer, 'name ExtS', 'ExtS', 9);
        S_EF_X7(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X7(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X7(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X7(Observer, 'ordinal 0', '0', 9);
        S_EF_X7(Observer, 'ordinal 1', '1', 9);
        S_EF_X7(Observer, 'ordinal 2', '2', 9);
        S_EF_X7(Observer, 'ordinal 10', '10', 9);
        S_EF_X7(Observer, 'ordinal 11', '11', 9);
        S_EF_X7(Observer, 'ordinal 99', '99', 9);
        S_EF_X7(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1|1|1');
        Observer.Expect('space', 'ok|1|1|1');
        Observer.Expect('two spaces', 'ok|1|1|1');
        Observer.Expect('tab', 'ok|1|1|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,,Beta cap, ');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Beta cap|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Blank0', 'ok|1|1|1');
        Observer.Expect('name Beta', 'ok|2|Beta cap|2');
        Observer.Expect('name ExtS', 'ok|10| |10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 2', 'ok|2|Beta cap|2');
        Observer.Expect('ordinal 10', 'ok|10| |10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,,Beta cap, ');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Beta cap|2');
        Observer.Verify();
    end;




    local procedure Start_EF_X8()
    begin
        Clear(Row);
        Row.EX8 := Row.EX8::Beta;
    end;

    local procedure U_EF_X8(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X8();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX8, Word, 9)
        else
            Ok := Evaluate(Row.EX8, Word);
        
        exit(Show(Ok, Row.EX8.AsInteger(), Format(Row.EX8), Format(Row.EX8, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X8(Word: Text; Fmt: Integer)
    begin
        Start_EF_X8();
        if Fmt = 9 then
            Evaluate(Row.EX8, Word, 9)
        else
            Evaluate(Row.EX8, Word);
    end;

    local procedure S_EF_X8(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X8(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX8.AsInteger(), Format(Row.EX8), Format(Row.EX8, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX8.AsInteger(), Format(Row.EX8), Format(Row.EX8, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X8_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X8('', 0));
        Observer.Observe('space', U_EF_X8(' ', 0));
        Observer.Observe('two spaces', U_EF_X8('  ', 0));
        Observer.Observe('tab', U_EF_X8(Tab(), 0));
        Observer.Observe('xyz', U_EF_X8('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X8('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X8('Beta', 0));
        Observer.Observe('name ExtN', U_EF_X8('ExtN', 0));
        Observer.Observe('name lower Alpha', U_EF_X8('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X8('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X8('Beta cap', 0));
        Observer.Observe('caption Ext cap', U_EF_X8('Ext cap', 0));
        Observer.Observe('ordinal 0', U_EF_X8('0', 0));
        Observer.Observe('ordinal 1', U_EF_X8('1', 0));
        Observer.Observe('ordinal 10', U_EF_X8('10', 0));
        Observer.Observe('ordinal 11', U_EF_X8('11', 0));
        Observer.Observe('ordinal 99', U_EF_X8('99', 0));
        Observer.Observe('ordinal -1', U_EF_X8('-1', 0));
        Observer.Expect('empty', 'rejected|1|Beta cap|1');
        Observer.Expect('space', 'rejected|1|Beta cap|1');
        Observer.Expect('two spaces', 'rejected|1|Beta cap|1');
        Observer.Expect('tab', 'rejected|1|Beta cap|1');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtN', 'ok|10|Ext cap|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('caption Ext cap', 'ok|10|Ext cap|10');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|Ext cap|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X8_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X8(Observer, 'empty', '', 0);
        S_EF_X8(Observer, 'space', ' ', 0);
        S_EF_X8(Observer, 'two spaces', '  ', 0);
        S_EF_X8(Observer, 'tab', Tab(), 0);
        S_EF_X8(Observer, 'xyz', 'xyz', 0);
        S_EF_X8(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X8(Observer, 'name Beta', 'Beta', 0);
        S_EF_X8(Observer, 'name ExtN', 'ExtN', 0);
        S_EF_X8(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X8(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X8(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X8(Observer, 'caption Ext cap', 'Ext cap', 0);
        S_EF_X8(Observer, 'ordinal 0', '0', 0);
        S_EF_X8(Observer, 'ordinal 1', '1', 0);
        S_EF_X8(Observer, 'ordinal 10', '10', 0);
        S_EF_X8(Observer, 'ordinal 11', '11', 0);
        S_EF_X8(Observer, 'ordinal 99', '99', 0);
        S_EF_X8(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|1|Beta cap|1');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|1|Beta cap|1');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|1|Beta cap|1');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|1|Beta cap|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtN', 'ok|10|Ext cap|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('caption Ext cap', 'ok|10|Ext cap|10');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|Ext cap|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_EF_X8_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X8('', 9));
        Observer.Observe('space', U_EF_X8(' ', 9));
        Observer.Observe('two spaces', U_EF_X8('  ', 9));
        Observer.Observe('tab', U_EF_X8(Tab(), 9));
        Observer.Observe('xyz', U_EF_X8('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X8('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X8('Beta', 9));
        Observer.Observe('name ExtN', U_EF_X8('ExtN', 9));
        Observer.Observe('name lower Alpha', U_EF_X8('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X8('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X8('Beta cap', 9));
        Observer.Observe('caption Ext cap', U_EF_X8('Ext cap', 9));
        Observer.Observe('ordinal 0', U_EF_X8('0', 9));
        Observer.Observe('ordinal 1', U_EF_X8('1', 9));
        Observer.Observe('ordinal 10', U_EF_X8('10', 9));
        Observer.Observe('ordinal 11', U_EF_X8('11', 9));
        Observer.Observe('ordinal 99', U_EF_X8('99', 9));
        Observer.Observe('ordinal -1', U_EF_X8('-1', 9));
        Observer.Expect('empty', 'rejected|1|Beta cap|1');
        Observer.Expect('space', 'rejected|1|Beta cap|1');
        Observer.Expect('two spaces', 'rejected|1|Beta cap|1');
        Observer.Expect('tab', 'rejected|1|Beta cap|1');
        Observer.Expect('xyz', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtN', 'ok|10|Ext cap|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('caption Ext cap', 'ok|10|Ext cap|10');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|Ext cap|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_EF_X8_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X8(Observer, 'empty', '', 9);
        S_EF_X8(Observer, 'space', ' ', 9);
        S_EF_X8(Observer, 'two spaces', '  ', 9);
        S_EF_X8(Observer, 'tab', Tab(), 9);
        S_EF_X8(Observer, 'xyz', 'xyz', 9);
        S_EF_X8(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X8(Observer, 'name Beta', 'Beta', 9);
        S_EF_X8(Observer, 'name ExtN', 'ExtN', 9);
        S_EF_X8(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X8(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X8(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X8(Observer, 'caption Ext cap', 'Ext cap', 9);
        S_EF_X8(Observer, 'ordinal 0', '0', 9);
        S_EF_X8(Observer, 'ordinal 1', '1', 9);
        S_EF_X8(Observer, 'ordinal 10', '10', 9);
        S_EF_X8(Observer, 'ordinal 11', '11', 9);
        S_EF_X8(Observer, 'ordinal 99', '99', 9);
        S_EF_X8(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|1|Beta cap|1');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|1|Beta cap|1');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|1|Beta cap|1');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|1|Beta cap|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Beta cap|1');
        Observer.Expect('name Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('name Beta', 'ok|1|Beta cap|1');
        Observer.Expect('name ExtN', 'ok|10|Ext cap|10');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Alpha cap', 'ok|0|Alpha cap|0');
        Observer.Expect('caption Beta cap', 'ok|1|Beta cap|1');
        Observer.Expect('caption Ext cap', 'ok|10|Ext cap|10');
        Observer.Expect('ordinal 0', 'ok|0|Alpha cap|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta cap|1');
        Observer.Expect('ordinal 10', 'ok|10|Ext cap|10');
        Observer.Expect('ordinal 11', 'ok|11|11|11');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha cap,Beta cap,Ext cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Beta cap|1');
        Observer.Verify();
    end;




    local procedure Start_EF_X9()
    begin
        Clear(Row);
        Row.EX9 := Row.EX9::Beta;
    end;

    local procedure U_EF_X9(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_EF_X9();
        if Fmt = 9 then
            Ok := Evaluate(Row.EX9, Word, 9)
        else
            Ok := Evaluate(Row.EX9, Word);
        
        exit(Show(Ok, Row.EX9.AsInteger(), Format(Row.EX9), Format(Row.EX9, 0, 9)));
    end;

    [TryFunction]
    local procedure T_EF_X9(Word: Text; Fmt: Integer)
    begin
        Start_EF_X9();
        if Fmt = 9 then
            Evaluate(Row.EX9, Word, 9)
        else
            Evaluate(Row.EX9, Word);
    end;

    local procedure S_EF_X9(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_EF_X9(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.EX9.AsInteger(), Format(Row.EX9), Format(Row.EX9, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.EX9.AsInteger(), Format(Row.EX9), Format(Row.EX9, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_EF_X9_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X9('', 0));
        Observer.Observe('space', U_EF_X9(' ', 0));
        Observer.Observe('two spaces', U_EF_X9('  ', 0));
        Observer.Observe('tab', U_EF_X9(Tab(), 0));
        Observer.Observe('xyz', U_EF_X9('xyz', 0));
        Observer.Observe('name Alpha', U_EF_X9('Alpha', 0));
        Observer.Observe('name Beta', U_EF_X9('Beta', 0));
        Observer.Observe('name ExtE', U_EF_X9('ExtE', 0));
        Observer.Observe('name ExtS', U_EF_X9('ExtS', 0));
        Observer.Observe('name lower Alpha', U_EF_X9('alpha', 0));
        Observer.Observe('caption Alpha cap', U_EF_X9('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_EF_X9('Beta cap', 0));
        Observer.Observe('ordinal 0', U_EF_X9('0', 0));
        Observer.Observe('ordinal 1', U_EF_X9('1', 0));
        Observer.Observe('ordinal 10', U_EF_X9('10', 0));
        Observer.Observe('ordinal 20', U_EF_X9('20', 0));
        Observer.Observe('ordinal 21', U_EF_X9('21', 0));
        Observer.Observe('ordinal 99', U_EF_X9('99', 0));
        Observer.Observe('ordinal -1', U_EF_X9('-1', 0));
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
    procedure OEM_EF_X9_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X9(Observer, 'empty', '', 0);
        S_EF_X9(Observer, 'space', ' ', 0);
        S_EF_X9(Observer, 'two spaces', '  ', 0);
        S_EF_X9(Observer, 'tab', Tab(), 0);
        S_EF_X9(Observer, 'xyz', 'xyz', 0);
        S_EF_X9(Observer, 'name Alpha', 'Alpha', 0);
        S_EF_X9(Observer, 'name Beta', 'Beta', 0);
        S_EF_X9(Observer, 'name ExtE', 'ExtE', 0);
        S_EF_X9(Observer, 'name ExtS', 'ExtS', 0);
        S_EF_X9(Observer, 'name lower Alpha', 'alpha', 0);
        S_EF_X9(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_EF_X9(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_EF_X9(Observer, 'ordinal 0', '0', 0);
        S_EF_X9(Observer, 'ordinal 1', '1', 0);
        S_EF_X9(Observer, 'ordinal 10', '10', 0);
        S_EF_X9(Observer, 'ordinal 20', '20', 0);
        S_EF_X9(Observer, 'ordinal 21', '21', 0);
        S_EF_X9(Observer, 'ordinal 99', '99', 0);
        S_EF_X9(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_EF_X9_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_EF_X9('', 9));
        Observer.Observe('space', U_EF_X9(' ', 9));
        Observer.Observe('two spaces', U_EF_X9('  ', 9));
        Observer.Observe('tab', U_EF_X9(Tab(), 9));
        Observer.Observe('xyz', U_EF_X9('xyz', 9));
        Observer.Observe('name Alpha', U_EF_X9('Alpha', 9));
        Observer.Observe('name Beta', U_EF_X9('Beta', 9));
        Observer.Observe('name ExtE', U_EF_X9('ExtE', 9));
        Observer.Observe('name ExtS', U_EF_X9('ExtS', 9));
        Observer.Observe('name lower Alpha', U_EF_X9('alpha', 9));
        Observer.Observe('caption Alpha cap', U_EF_X9('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_EF_X9('Beta cap', 9));
        Observer.Observe('ordinal 0', U_EF_X9('0', 9));
        Observer.Observe('ordinal 1', U_EF_X9('1', 9));
        Observer.Observe('ordinal 10', U_EF_X9('10', 9));
        Observer.Observe('ordinal 20', U_EF_X9('20', 9));
        Observer.Observe('ordinal 21', U_EF_X9('21', 9));
        Observer.Observe('ordinal 99', U_EF_X9('99', 9));
        Observer.Observe('ordinal -1', U_EF_X9('-1', 9));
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
    procedure OEM_EF_X9_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_EF_X9(Observer, 'empty', '', 9);
        S_EF_X9(Observer, 'space', ' ', 9);
        S_EF_X9(Observer, 'two spaces', '  ', 9);
        S_EF_X9(Observer, 'tab', Tab(), 9);
        S_EF_X9(Observer, 'xyz', 'xyz', 9);
        S_EF_X9(Observer, 'name Alpha', 'Alpha', 9);
        S_EF_X9(Observer, 'name Beta', 'Beta', 9);
        S_EF_X9(Observer, 'name ExtE', 'ExtE', 9);
        S_EF_X9(Observer, 'name ExtS', 'ExtS', 9);
        S_EF_X9(Observer, 'name lower Alpha', 'alpha', 9);
        S_EF_X9(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_EF_X9(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_EF_X9(Observer, 'ordinal 0', '0', 9);
        S_EF_X9(Observer, 'ordinal 1', '1', 9);
        S_EF_X9(Observer, 'ordinal 10', '10', 9);
        S_EF_X9(Observer, 'ordinal 20', '20', 9);
        S_EF_X9(Observer, 'ordinal 21', '21', 9);
        S_EF_X9(Observer, 'ordinal 99', '99', 9);
        S_EF_X9(Observer, 'ordinal -1', '-1', 9);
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
