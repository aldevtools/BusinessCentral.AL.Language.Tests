// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of EvalOptionEnumTextObjects.al
// Probe: from al-runner issue 9468 (Evaluate of a text into Option and Enum targets, shapes beyond EvalOptionBlankCaptions.al). Each test reads the texts
//   '', ' ', two blanks, a TAB, 'xyz', member names (also in lower case), captions and ordinals (members, the count, 99 and -1) into the target, once with
//   the result used and once as a statement, each without a format number and with format number 9. Per text it records the return value, the ordinal
//   after the call, Format of the result without and with format 9 (used form), and the error text and code with the ordinal after the call (statement
//   form). The start value is the last member declared in the base enum or option, so a kept value shows.
//   Targets: Option variables (names 'Alpha,Beta,Gamma', ' ' first, '' first, 'None' in the middle) and Option fields with 1, 2 or 3 members whose captions equal the names, differing captions, and the blank shapes of EvalOptionBlankCaptions.al (reporter field with and without OptionCaptionML, '' / ' ' / 'None' members with blank captions at the first and in the middle).
// Facts: see the Expect lines. BC 27.5, 28.5 and 29.0 gave identical values for every cell, so there is no version guard.
// BC versions: 27+ (tested by the corpus CI matrix)

codeunit 80832 "LT OEM Option Evaluate"
{
    Subtype = Test;

    var
        Row: Record "LT OEM Row" temporary;
        RecRef: RecordRef;
        FldRef: FieldRef;
        V_Names3: Option Alpha,Beta,Gamma;
        V_SpaceName: Option " ",A,B;
        V_EmptyName: Option "",A,B;
        V_NoneMid: Option A,None,B;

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

    local procedure Start_OV_Names3()
    begin
        Clear(Row);
        V_Names3 := 2;
    end;

    local procedure U_OV_Names3(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OV_Names3();
        if Fmt = 9 then
            Ok := Evaluate(V_Names3, Word, 9)
        else
            Ok := Evaluate(V_Names3, Word);
        
        exit(Show(Ok, V_Names3, Format(V_Names3), Format(V_Names3, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OV_Names3(Word: Text; Fmt: Integer)
    begin
        Start_OV_Names3();
        if Fmt = 9 then
            Evaluate(V_Names3, Word, 9)
        else
            Evaluate(V_Names3, Word);
    end;

    local procedure S_OV_Names3(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OV_Names3(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, V_Names3, Format(V_Names3), Format(V_Names3, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, V_Names3, Format(V_Names3), Format(V_Names3, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OV_Names3_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OV_Names3('', 0));
        Observer.Observe('space', U_OV_Names3(' ', 0));
        Observer.Observe('two spaces', U_OV_Names3('  ', 0));
        Observer.Observe('tab', U_OV_Names3(Tab(), 0));
        Observer.Observe('xyz', U_OV_Names3('xyz', 0));
        Observer.Observe('name Alpha', U_OV_Names3('Alpha', 0));
        Observer.Observe('name Beta', U_OV_Names3('Beta', 0));
        Observer.Observe('name Gamma', U_OV_Names3('Gamma', 0));
        Observer.Observe('name lower Alpha', U_OV_Names3('alpha', 0));
        Observer.Observe('ordinal 0', U_OV_Names3('0', 0));
        Observer.Observe('ordinal 1', U_OV_Names3('1', 0));
        Observer.Observe('ordinal 2', U_OV_Names3('2', 0));
        Observer.Observe('ordinal 3', U_OV_Names3('3', 0));
        Observer.Observe('ordinal 99', U_OV_Names3('99', 0));
        Observer.Observe('ordinal -1', U_OV_Names3('-1', 0));
        Observer.Expect('empty', 'rejected|2|Gamma|2');
        Observer.Expect('space', 'rejected|2|Gamma|2');
        Observer.Expect('two spaces', 'rejected|2|Gamma|2');
        Observer.Expect('tab', 'rejected|2|Gamma|2');
        Observer.Expect('xyz', 'rejected|2|Gamma|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Gamma|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OV_Names3_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OV_Names3(Observer, 'empty', '', 0);
        S_OV_Names3(Observer, 'space', ' ', 0);
        S_OV_Names3(Observer, 'two spaces', '  ', 0);
        S_OV_Names3(Observer, 'tab', Tab(), 0);
        S_OV_Names3(Observer, 'xyz', 'xyz', 0);
        S_OV_Names3(Observer, 'name Alpha', 'Alpha', 0);
        S_OV_Names3(Observer, 'name Beta', 'Beta', 0);
        S_OV_Names3(Observer, 'name Gamma', 'Gamma', 0);
        S_OV_Names3(Observer, 'name lower Alpha', 'alpha', 0);
        S_OV_Names3(Observer, 'ordinal 0', '0', 0);
        S_OV_Names3(Observer, 'ordinal 1', '1', 0);
        S_OV_Names3(Observer, 'ordinal 2', '2', 0);
        S_OV_Names3(Observer, 'ordinal 3', '3', 0);
        S_OV_Names3(Observer, 'ordinal 99', '99', 0);
        S_OV_Names3(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|Gamma|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|Gamma|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|Gamma|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|Gamma|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Gamma|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Gamma|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OV_Names3_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OV_Names3('', 9));
        Observer.Observe('space', U_OV_Names3(' ', 9));
        Observer.Observe('two spaces', U_OV_Names3('  ', 9));
        Observer.Observe('tab', U_OV_Names3(Tab(), 9));
        Observer.Observe('xyz', U_OV_Names3('xyz', 9));
        Observer.Observe('name Alpha', U_OV_Names3('Alpha', 9));
        Observer.Observe('name Beta', U_OV_Names3('Beta', 9));
        Observer.Observe('name Gamma', U_OV_Names3('Gamma', 9));
        Observer.Observe('name lower Alpha', U_OV_Names3('alpha', 9));
        Observer.Observe('ordinal 0', U_OV_Names3('0', 9));
        Observer.Observe('ordinal 1', U_OV_Names3('1', 9));
        Observer.Observe('ordinal 2', U_OV_Names3('2', 9));
        Observer.Observe('ordinal 3', U_OV_Names3('3', 9));
        Observer.Observe('ordinal 99', U_OV_Names3('99', 9));
        Observer.Observe('ordinal -1', U_OV_Names3('-1', 9));
        Observer.Expect('empty', 'rejected|2|Gamma|2');
        Observer.Expect('space', 'rejected|2|Gamma|2');
        Observer.Expect('two spaces', 'rejected|2|Gamma|2');
        Observer.Expect('tab', 'rejected|2|Gamma|2');
        Observer.Expect('xyz', 'rejected|2|Gamma|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Gamma|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OV_Names3_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OV_Names3(Observer, 'empty', '', 9);
        S_OV_Names3(Observer, 'space', ' ', 9);
        S_OV_Names3(Observer, 'two spaces', '  ', 9);
        S_OV_Names3(Observer, 'tab', Tab(), 9);
        S_OV_Names3(Observer, 'xyz', 'xyz', 9);
        S_OV_Names3(Observer, 'name Alpha', 'Alpha', 9);
        S_OV_Names3(Observer, 'name Beta', 'Beta', 9);
        S_OV_Names3(Observer, 'name Gamma', 'Gamma', 9);
        S_OV_Names3(Observer, 'name lower Alpha', 'alpha', 9);
        S_OV_Names3(Observer, 'ordinal 0', '0', 9);
        S_OV_Names3(Observer, 'ordinal 1', '1', 9);
        S_OV_Names3(Observer, 'ordinal 2', '2', 9);
        S_OV_Names3(Observer, 'ordinal 3', '3', 9);
        S_OV_Names3(Observer, 'ordinal 99', '99', 9);
        S_OV_Names3(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|Gamma|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|Gamma|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|Gamma|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|Gamma|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Gamma|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Gamma|2');
        Observer.Verify();
    end;




    local procedure Start_OV_SpaceName()
    begin
        Clear(Row);
        V_SpaceName := 2;
    end;

    local procedure U_OV_SpaceName(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OV_SpaceName();
        if Fmt = 9 then
            Ok := Evaluate(V_SpaceName, Word, 9)
        else
            Ok := Evaluate(V_SpaceName, Word);
        
        exit(Show(Ok, V_SpaceName, Format(V_SpaceName), Format(V_SpaceName, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OV_SpaceName(Word: Text; Fmt: Integer)
    begin
        Start_OV_SpaceName();
        if Fmt = 9 then
            Evaluate(V_SpaceName, Word, 9)
        else
            Evaluate(V_SpaceName, Word);
    end;

    local procedure S_OV_SpaceName(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OV_SpaceName(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, V_SpaceName, Format(V_SpaceName), Format(V_SpaceName, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, V_SpaceName, Format(V_SpaceName), Format(V_SpaceName, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OV_SpaceName_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OV_SpaceName('', 0));
        Observer.Observe('space', U_OV_SpaceName(' ', 0));
        Observer.Observe('two spaces', U_OV_SpaceName('  ', 0));
        Observer.Observe('tab', U_OV_SpaceName(Tab(), 0));
        Observer.Observe('xyz', U_OV_SpaceName('xyz', 0));
        Observer.Observe('name A', U_OV_SpaceName('A', 0));
        Observer.Observe('name B', U_OV_SpaceName('B', 0));
        Observer.Observe('name lower A', U_OV_SpaceName('a', 0));
        Observer.Observe('ordinal 0', U_OV_SpaceName('0', 0));
        Observer.Observe('ordinal 1', U_OV_SpaceName('1', 0));
        Observer.Observe('ordinal 2', U_OV_SpaceName('2', 0));
        Observer.Observe('ordinal 3', U_OV_SpaceName('3', 0));
        Observer.Observe('ordinal 99', U_OV_SpaceName('99', 0));
        Observer.Observe('ordinal -1', U_OV_SpaceName('-1', 0));
        Observer.Expect('empty', 'ok|0| |0');
        Observer.Expect('space', 'ok|0| |0');
        Observer.Expect('two spaces', 'ok|0| |0');
        Observer.Expect('tab', 'ok|0| |0');
        Observer.Expect('xyz', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|1|A|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|1|A|1');
        Observer.Expect('ordinal 0', 'ok|0| |0');
        Observer.Expect('ordinal 1', 'ok|1|A|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OV_SpaceName_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OV_SpaceName(Observer, 'empty', '', 0);
        S_OV_SpaceName(Observer, 'space', ' ', 0);
        S_OV_SpaceName(Observer, 'two spaces', '  ', 0);
        S_OV_SpaceName(Observer, 'tab', Tab(), 0);
        S_OV_SpaceName(Observer, 'xyz', 'xyz', 0);
        S_OV_SpaceName(Observer, 'name A', 'A', 0);
        S_OV_SpaceName(Observer, 'name B', 'B', 0);
        S_OV_SpaceName(Observer, 'name lower A', 'a', 0);
        S_OV_SpaceName(Observer, 'ordinal 0', '0', 0);
        S_OV_SpaceName(Observer, 'ordinal 1', '1', 0);
        S_OV_SpaceName(Observer, 'ordinal 2', '2', 0);
        S_OV_SpaceName(Observer, 'ordinal 3', '3', 0);
        S_OV_SpaceName(Observer, 'ordinal 99', '99', 0);
        S_OV_SpaceName(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|0| |0');
        Observer.Expect('space', 'ok|0| |0');
        Observer.Expect('two spaces', 'ok|0| |0');
        Observer.Expect('tab', 'ok|0| |0');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are:  ,A,B');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|1|A|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|1|A|1');
        Observer.Expect('ordinal 0', 'ok|0| |0');
        Observer.Expect('ordinal 1', 'ok|1|A|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are:  ,A,B');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OV_SpaceName_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OV_SpaceName('', 9));
        Observer.Observe('space', U_OV_SpaceName(' ', 9));
        Observer.Observe('two spaces', U_OV_SpaceName('  ', 9));
        Observer.Observe('tab', U_OV_SpaceName(Tab(), 9));
        Observer.Observe('xyz', U_OV_SpaceName('xyz', 9));
        Observer.Observe('name A', U_OV_SpaceName('A', 9));
        Observer.Observe('name B', U_OV_SpaceName('B', 9));
        Observer.Observe('name lower A', U_OV_SpaceName('a', 9));
        Observer.Observe('ordinal 0', U_OV_SpaceName('0', 9));
        Observer.Observe('ordinal 1', U_OV_SpaceName('1', 9));
        Observer.Observe('ordinal 2', U_OV_SpaceName('2', 9));
        Observer.Observe('ordinal 3', U_OV_SpaceName('3', 9));
        Observer.Observe('ordinal 99', U_OV_SpaceName('99', 9));
        Observer.Observe('ordinal -1', U_OV_SpaceName('-1', 9));
        Observer.Expect('empty', 'ok|0| |0');
        Observer.Expect('space', 'ok|0| |0');
        Observer.Expect('two spaces', 'ok|0| |0');
        Observer.Expect('tab', 'ok|0| |0');
        Observer.Expect('xyz', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|1|A|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|1|A|1');
        Observer.Expect('ordinal 0', 'ok|0| |0');
        Observer.Expect('ordinal 1', 'ok|1|A|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OV_SpaceName_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OV_SpaceName(Observer, 'empty', '', 9);
        S_OV_SpaceName(Observer, 'space', ' ', 9);
        S_OV_SpaceName(Observer, 'two spaces', '  ', 9);
        S_OV_SpaceName(Observer, 'tab', Tab(), 9);
        S_OV_SpaceName(Observer, 'xyz', 'xyz', 9);
        S_OV_SpaceName(Observer, 'name A', 'A', 9);
        S_OV_SpaceName(Observer, 'name B', 'B', 9);
        S_OV_SpaceName(Observer, 'name lower A', 'a', 9);
        S_OV_SpaceName(Observer, 'ordinal 0', '0', 9);
        S_OV_SpaceName(Observer, 'ordinal 1', '1', 9);
        S_OV_SpaceName(Observer, 'ordinal 2', '2', 9);
        S_OV_SpaceName(Observer, 'ordinal 3', '3', 9);
        S_OV_SpaceName(Observer, 'ordinal 99', '99', 9);
        S_OV_SpaceName(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|0| |0');
        Observer.Expect('space', 'ok|0| |0');
        Observer.Expect('two spaces', 'ok|0| |0');
        Observer.Expect('tab', 'ok|0| |0');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are:  ,A,B');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|1|A|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|1|A|1');
        Observer.Expect('ordinal 0', 'ok|0| |0');
        Observer.Expect('ordinal 1', 'ok|1|A|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are:  ,A,B');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B|2');
        Observer.Verify();
    end;




    local procedure Start_OV_EmptyName()
    begin
        Clear(Row);
        V_EmptyName := 2;
    end;

    local procedure U_OV_EmptyName(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OV_EmptyName();
        if Fmt = 9 then
            Ok := Evaluate(V_EmptyName, Word, 9)
        else
            Ok := Evaluate(V_EmptyName, Word);
        
        exit(Show(Ok, V_EmptyName, Format(V_EmptyName), Format(V_EmptyName, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OV_EmptyName(Word: Text; Fmt: Integer)
    begin
        Start_OV_EmptyName();
        if Fmt = 9 then
            Evaluate(V_EmptyName, Word, 9)
        else
            Evaluate(V_EmptyName, Word);
    end;

    local procedure S_OV_EmptyName(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OV_EmptyName(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, V_EmptyName, Format(V_EmptyName), Format(V_EmptyName, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, V_EmptyName, Format(V_EmptyName), Format(V_EmptyName, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OV_EmptyName_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OV_EmptyName('', 0));
        Observer.Observe('space', U_OV_EmptyName(' ', 0));
        Observer.Observe('two spaces', U_OV_EmptyName('  ', 0));
        Observer.Observe('tab', U_OV_EmptyName(Tab(), 0));
        Observer.Observe('xyz', U_OV_EmptyName('xyz', 0));
        Observer.Observe('name A', U_OV_EmptyName('A', 0));
        Observer.Observe('name B', U_OV_EmptyName('B', 0));
        Observer.Observe('name lower A', U_OV_EmptyName('a', 0));
        Observer.Observe('ordinal 0', U_OV_EmptyName('0', 0));
        Observer.Observe('ordinal 1', U_OV_EmptyName('1', 0));
        Observer.Observe('ordinal 2', U_OV_EmptyName('2', 0));
        Observer.Observe('ordinal 3', U_OV_EmptyName('3', 0));
        Observer.Observe('ordinal 99', U_OV_EmptyName('99', 0));
        Observer.Observe('ordinal -1', U_OV_EmptyName('-1', 0));
        Observer.Expect('empty', 'rejected|2|B|2');
        Observer.Expect('space', 'rejected|2|B|2');
        Observer.Expect('two spaces', 'rejected|2|B|2');
        Observer.Expect('tab', 'rejected|2|B|2');
        Observer.Expect('xyz', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|1|A|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|1|A|1');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|A|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OV_EmptyName_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OV_EmptyName(Observer, 'empty', '', 0);
        S_OV_EmptyName(Observer, 'space', ' ', 0);
        S_OV_EmptyName(Observer, 'two spaces', '  ', 0);
        S_OV_EmptyName(Observer, 'tab', Tab(), 0);
        S_OV_EmptyName(Observer, 'xyz', 'xyz', 0);
        S_OV_EmptyName(Observer, 'name A', 'A', 0);
        S_OV_EmptyName(Observer, 'name B', 'B', 0);
        S_OV_EmptyName(Observer, 'name lower A', 'a', 0);
        S_OV_EmptyName(Observer, 'ordinal 0', '0', 0);
        S_OV_EmptyName(Observer, 'ordinal 1', '1', 0);
        S_OV_EmptyName(Observer, 'ordinal 2', '2', 0);
        S_OV_EmptyName(Observer, 'ordinal 3', '3', 0);
        S_OV_EmptyName(Observer, 'ordinal 99', '99', 0);
        S_OV_EmptyName(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: ,A,B');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: ,A,B');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: ,A,B');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: ,A,B');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: ,A,B');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|1|A|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|1|A|1');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|A|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: ,A,B');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OV_EmptyName_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OV_EmptyName('', 9));
        Observer.Observe('space', U_OV_EmptyName(' ', 9));
        Observer.Observe('two spaces', U_OV_EmptyName('  ', 9));
        Observer.Observe('tab', U_OV_EmptyName(Tab(), 9));
        Observer.Observe('xyz', U_OV_EmptyName('xyz', 9));
        Observer.Observe('name A', U_OV_EmptyName('A', 9));
        Observer.Observe('name B', U_OV_EmptyName('B', 9));
        Observer.Observe('name lower A', U_OV_EmptyName('a', 9));
        Observer.Observe('ordinal 0', U_OV_EmptyName('0', 9));
        Observer.Observe('ordinal 1', U_OV_EmptyName('1', 9));
        Observer.Observe('ordinal 2', U_OV_EmptyName('2', 9));
        Observer.Observe('ordinal 3', U_OV_EmptyName('3', 9));
        Observer.Observe('ordinal 99', U_OV_EmptyName('99', 9));
        Observer.Observe('ordinal -1', U_OV_EmptyName('-1', 9));
        Observer.Expect('empty', 'rejected|2|B|2');
        Observer.Expect('space', 'rejected|2|B|2');
        Observer.Expect('two spaces', 'rejected|2|B|2');
        Observer.Expect('tab', 'rejected|2|B|2');
        Observer.Expect('xyz', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|1|A|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|1|A|1');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|A|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OV_EmptyName_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OV_EmptyName(Observer, 'empty', '', 9);
        S_OV_EmptyName(Observer, 'space', ' ', 9);
        S_OV_EmptyName(Observer, 'two spaces', '  ', 9);
        S_OV_EmptyName(Observer, 'tab', Tab(), 9);
        S_OV_EmptyName(Observer, 'xyz', 'xyz', 9);
        S_OV_EmptyName(Observer, 'name A', 'A', 9);
        S_OV_EmptyName(Observer, 'name B', 'B', 9);
        S_OV_EmptyName(Observer, 'name lower A', 'a', 9);
        S_OV_EmptyName(Observer, 'ordinal 0', '0', 9);
        S_OV_EmptyName(Observer, 'ordinal 1', '1', 9);
        S_OV_EmptyName(Observer, 'ordinal 2', '2', 9);
        S_OV_EmptyName(Observer, 'ordinal 3', '3', 9);
        S_OV_EmptyName(Observer, 'ordinal 99', '99', 9);
        S_OV_EmptyName(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: ,A,B');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: ,A,B');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: ,A,B');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: ,A,B');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: ,A,B');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|1|A|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|1|A|1');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|A|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: ,A,B');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B|2');
        Observer.Verify();
    end;




    local procedure Start_OV_NoneMid()
    begin
        Clear(Row);
        V_NoneMid := 2;
    end;

    local procedure U_OV_NoneMid(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OV_NoneMid();
        if Fmt = 9 then
            Ok := Evaluate(V_NoneMid, Word, 9)
        else
            Ok := Evaluate(V_NoneMid, Word);
        
        exit(Show(Ok, V_NoneMid, Format(V_NoneMid), Format(V_NoneMid, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OV_NoneMid(Word: Text; Fmt: Integer)
    begin
        Start_OV_NoneMid();
        if Fmt = 9 then
            Evaluate(V_NoneMid, Word, 9)
        else
            Evaluate(V_NoneMid, Word);
    end;

    local procedure S_OV_NoneMid(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OV_NoneMid(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, V_NoneMid, Format(V_NoneMid), Format(V_NoneMid, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, V_NoneMid, Format(V_NoneMid), Format(V_NoneMid, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OV_NoneMid_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OV_NoneMid('', 0));
        Observer.Observe('space', U_OV_NoneMid(' ', 0));
        Observer.Observe('two spaces', U_OV_NoneMid('  ', 0));
        Observer.Observe('tab', U_OV_NoneMid(Tab(), 0));
        Observer.Observe('xyz', U_OV_NoneMid('xyz', 0));
        Observer.Observe('name A', U_OV_NoneMid('A', 0));
        Observer.Observe('name None', U_OV_NoneMid('None', 0));
        Observer.Observe('name B', U_OV_NoneMid('B', 0));
        Observer.Observe('name lower A', U_OV_NoneMid('a', 0));
        Observer.Observe('ordinal 0', U_OV_NoneMid('0', 0));
        Observer.Observe('ordinal 1', U_OV_NoneMid('1', 0));
        Observer.Observe('ordinal 2', U_OV_NoneMid('2', 0));
        Observer.Observe('ordinal 3', U_OV_NoneMid('3', 0));
        Observer.Observe('ordinal 99', U_OV_NoneMid('99', 0));
        Observer.Observe('ordinal -1', U_OV_NoneMid('-1', 0));
        Observer.Expect('empty', 'rejected|2|B|2');
        Observer.Expect('space', 'rejected|2|B|2');
        Observer.Expect('two spaces', 'rejected|2|B|2');
        Observer.Expect('tab', 'rejected|2|B|2');
        Observer.Expect('xyz', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|0|A|0');
        Observer.Expect('name None', 'ok|1|None|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|0|A|0');
        Observer.Expect('ordinal 0', 'ok|0|A|0');
        Observer.Expect('ordinal 1', 'ok|1|None|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OV_NoneMid_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OV_NoneMid(Observer, 'empty', '', 0);
        S_OV_NoneMid(Observer, 'space', ' ', 0);
        S_OV_NoneMid(Observer, 'two spaces', '  ', 0);
        S_OV_NoneMid(Observer, 'tab', Tab(), 0);
        S_OV_NoneMid(Observer, 'xyz', 'xyz', 0);
        S_OV_NoneMid(Observer, 'name A', 'A', 0);
        S_OV_NoneMid(Observer, 'name None', 'None', 0);
        S_OV_NoneMid(Observer, 'name B', 'B', 0);
        S_OV_NoneMid(Observer, 'name lower A', 'a', 0);
        S_OV_NoneMid(Observer, 'ordinal 0', '0', 0);
        S_OV_NoneMid(Observer, 'ordinal 1', '1', 0);
        S_OV_NoneMid(Observer, 'ordinal 2', '2', 0);
        S_OV_NoneMid(Observer, 'ordinal 3', '3', 0);
        S_OV_NoneMid(Observer, 'ordinal 99', '99', 0);
        S_OV_NoneMid(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: A,None,B');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: A,None,B');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: A,None,B');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: A,None,B');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: A,None,B');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|0|A|0');
        Observer.Expect('name None', 'ok|1|None|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|0|A|0');
        Observer.Expect('ordinal 0', 'ok|0|A|0');
        Observer.Expect('ordinal 1', 'ok|1|None|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: A,None,B');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OV_NoneMid_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OV_NoneMid('', 9));
        Observer.Observe('space', U_OV_NoneMid(' ', 9));
        Observer.Observe('two spaces', U_OV_NoneMid('  ', 9));
        Observer.Observe('tab', U_OV_NoneMid(Tab(), 9));
        Observer.Observe('xyz', U_OV_NoneMid('xyz', 9));
        Observer.Observe('name A', U_OV_NoneMid('A', 9));
        Observer.Observe('name None', U_OV_NoneMid('None', 9));
        Observer.Observe('name B', U_OV_NoneMid('B', 9));
        Observer.Observe('name lower A', U_OV_NoneMid('a', 9));
        Observer.Observe('ordinal 0', U_OV_NoneMid('0', 9));
        Observer.Observe('ordinal 1', U_OV_NoneMid('1', 9));
        Observer.Observe('ordinal 2', U_OV_NoneMid('2', 9));
        Observer.Observe('ordinal 3', U_OV_NoneMid('3', 9));
        Observer.Observe('ordinal 99', U_OV_NoneMid('99', 9));
        Observer.Observe('ordinal -1', U_OV_NoneMid('-1', 9));
        Observer.Expect('empty', 'rejected|2|B|2');
        Observer.Expect('space', 'rejected|2|B|2');
        Observer.Expect('two spaces', 'rejected|2|B|2');
        Observer.Expect('tab', 'rejected|2|B|2');
        Observer.Expect('xyz', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|0|A|0');
        Observer.Expect('name None', 'ok|1|None|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|0|A|0');
        Observer.Expect('ordinal 0', 'ok|0|A|0');
        Observer.Expect('ordinal 1', 'ok|1|None|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OV_NoneMid_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OV_NoneMid(Observer, 'empty', '', 9);
        S_OV_NoneMid(Observer, 'space', ' ', 9);
        S_OV_NoneMid(Observer, 'two spaces', '  ', 9);
        S_OV_NoneMid(Observer, 'tab', Tab(), 9);
        S_OV_NoneMid(Observer, 'xyz', 'xyz', 9);
        S_OV_NoneMid(Observer, 'name A', 'A', 9);
        S_OV_NoneMid(Observer, 'name None', 'None', 9);
        S_OV_NoneMid(Observer, 'name B', 'B', 9);
        S_OV_NoneMid(Observer, 'name lower A', 'a', 9);
        S_OV_NoneMid(Observer, 'ordinal 0', '0', 9);
        S_OV_NoneMid(Observer, 'ordinal 1', '1', 9);
        S_OV_NoneMid(Observer, 'ordinal 2', '2', 9);
        S_OV_NoneMid(Observer, 'ordinal 3', '3', 9);
        S_OV_NoneMid(Observer, 'ordinal 99', '99', 9);
        S_OV_NoneMid(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: A,None,B');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: A,None,B');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: A,None,B');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: A,None,B');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: A,None,B');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B|2');
        Observer.Expect('name A', 'ok|0|A|0');
        Observer.Expect('name None', 'ok|1|None|1');
        Observer.Expect('name B', 'ok|2|B|2');
        Observer.Expect('name lower A', 'ok|0|A|0');
        Observer.Expect('ordinal 0', 'ok|0|A|0');
        Observer.Expect('ordinal 1', 'ok|1|None|1');
        Observer.Expect('ordinal 2', 'ok|2|B|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: A,None,B');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B|2');
        Observer.Verify();
    end;




    local procedure Start_OF_Cap3()
    begin
        Clear(Row);
        Row.OCap3 := 2;
    end;

    local procedure U_OF_Cap3(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_Cap3();
        if Fmt = 9 then
            Ok := Evaluate(Row.OCap3, Word, 9)
        else
            Ok := Evaluate(Row.OCap3, Word);
        
        exit(Show(Ok, Row.OCap3, Format(Row.OCap3), Format(Row.OCap3, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_Cap3(Word: Text; Fmt: Integer)
    begin
        Start_OF_Cap3();
        if Fmt = 9 then
            Evaluate(Row.OCap3, Word, 9)
        else
            Evaluate(Row.OCap3, Word);
    end;

    local procedure S_OF_Cap3(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_Cap3(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OCap3, Format(Row.OCap3), Format(Row.OCap3, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OCap3, Format(Row.OCap3), Format(Row.OCap3, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_Cap3_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Cap3('', 0));
        Observer.Observe('space', U_OF_Cap3(' ', 0));
        Observer.Observe('two spaces', U_OF_Cap3('  ', 0));
        Observer.Observe('tab', U_OF_Cap3(Tab(), 0));
        Observer.Observe('xyz', U_OF_Cap3('xyz', 0));
        Observer.Observe('name Alpha', U_OF_Cap3('Alpha', 0));
        Observer.Observe('name Beta', U_OF_Cap3('Beta', 0));
        Observer.Observe('name Gamma', U_OF_Cap3('Gamma', 0));
        Observer.Observe('name lower Alpha', U_OF_Cap3('alpha', 0));
        Observer.Observe('caption Alpha cap', U_OF_Cap3('Alpha cap', 0));
        Observer.Observe('caption Beta cap', U_OF_Cap3('Beta cap', 0));
        Observer.Observe('caption Gamma cap', U_OF_Cap3('Gamma cap', 0));
        Observer.Observe('ordinal 0', U_OF_Cap3('0', 0));
        Observer.Observe('ordinal 1', U_OF_Cap3('1', 0));
        Observer.Observe('ordinal 2', U_OF_Cap3('2', 0));
        Observer.Observe('ordinal 3', U_OF_Cap3('3', 0));
        Observer.Observe('ordinal 99', U_OF_Cap3('99', 0));
        Observer.Observe('ordinal -1', U_OF_Cap3('-1', 0));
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
    procedure OEM_OF_Cap3_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Cap3(Observer, 'empty', '', 0);
        S_OF_Cap3(Observer, 'space', ' ', 0);
        S_OF_Cap3(Observer, 'two spaces', '  ', 0);
        S_OF_Cap3(Observer, 'tab', Tab(), 0);
        S_OF_Cap3(Observer, 'xyz', 'xyz', 0);
        S_OF_Cap3(Observer, 'name Alpha', 'Alpha', 0);
        S_OF_Cap3(Observer, 'name Beta', 'Beta', 0);
        S_OF_Cap3(Observer, 'name Gamma', 'Gamma', 0);
        S_OF_Cap3(Observer, 'name lower Alpha', 'alpha', 0);
        S_OF_Cap3(Observer, 'caption Alpha cap', 'Alpha cap', 0);
        S_OF_Cap3(Observer, 'caption Beta cap', 'Beta cap', 0);
        S_OF_Cap3(Observer, 'caption Gamma cap', 'Gamma cap', 0);
        S_OF_Cap3(Observer, 'ordinal 0', '0', 0);
        S_OF_Cap3(Observer, 'ordinal 1', '1', 0);
        S_OF_Cap3(Observer, 'ordinal 2', '2', 0);
        S_OF_Cap3(Observer, 'ordinal 3', '3', 0);
        S_OF_Cap3(Observer, 'ordinal 99', '99', 0);
        S_OF_Cap3(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_OF_Cap3_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Cap3('', 9));
        Observer.Observe('space', U_OF_Cap3(' ', 9));
        Observer.Observe('two spaces', U_OF_Cap3('  ', 9));
        Observer.Observe('tab', U_OF_Cap3(Tab(), 9));
        Observer.Observe('xyz', U_OF_Cap3('xyz', 9));
        Observer.Observe('name Alpha', U_OF_Cap3('Alpha', 9));
        Observer.Observe('name Beta', U_OF_Cap3('Beta', 9));
        Observer.Observe('name Gamma', U_OF_Cap3('Gamma', 9));
        Observer.Observe('name lower Alpha', U_OF_Cap3('alpha', 9));
        Observer.Observe('caption Alpha cap', U_OF_Cap3('Alpha cap', 9));
        Observer.Observe('caption Beta cap', U_OF_Cap3('Beta cap', 9));
        Observer.Observe('caption Gamma cap', U_OF_Cap3('Gamma cap', 9));
        Observer.Observe('ordinal 0', U_OF_Cap3('0', 9));
        Observer.Observe('ordinal 1', U_OF_Cap3('1', 9));
        Observer.Observe('ordinal 2', U_OF_Cap3('2', 9));
        Observer.Observe('ordinal 3', U_OF_Cap3('3', 9));
        Observer.Observe('ordinal 99', U_OF_Cap3('99', 9));
        Observer.Observe('ordinal -1', U_OF_Cap3('-1', 9));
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
    procedure OEM_OF_Cap3_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Cap3(Observer, 'empty', '', 9);
        S_OF_Cap3(Observer, 'space', ' ', 9);
        S_OF_Cap3(Observer, 'two spaces', '  ', 9);
        S_OF_Cap3(Observer, 'tab', Tab(), 9);
        S_OF_Cap3(Observer, 'xyz', 'xyz', 9);
        S_OF_Cap3(Observer, 'name Alpha', 'Alpha', 9);
        S_OF_Cap3(Observer, 'name Beta', 'Beta', 9);
        S_OF_Cap3(Observer, 'name Gamma', 'Gamma', 9);
        S_OF_Cap3(Observer, 'name lower Alpha', 'alpha', 9);
        S_OF_Cap3(Observer, 'caption Alpha cap', 'Alpha cap', 9);
        S_OF_Cap3(Observer, 'caption Beta cap', 'Beta cap', 9);
        S_OF_Cap3(Observer, 'caption Gamma cap', 'Gamma cap', 9);
        S_OF_Cap3(Observer, 'ordinal 0', '0', 9);
        S_OF_Cap3(Observer, 'ordinal 1', '1', 9);
        S_OF_Cap3(Observer, 'ordinal 2', '2', 9);
        S_OF_Cap3(Observer, 'ordinal 3', '3', 9);
        S_OF_Cap3(Observer, 'ordinal 99', '99', 9);
        S_OF_Cap3(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_OF_Eq1()
    begin
        Clear(Row);
        Row.OEq1 := 0;
    end;

    local procedure U_OF_Eq1(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_Eq1();
        if Fmt = 9 then
            Ok := Evaluate(Row.OEq1, Word, 9)
        else
            Ok := Evaluate(Row.OEq1, Word);
        
        exit(Show(Ok, Row.OEq1, Format(Row.OEq1), Format(Row.OEq1, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_Eq1(Word: Text; Fmt: Integer)
    begin
        Start_OF_Eq1();
        if Fmt = 9 then
            Evaluate(Row.OEq1, Word, 9)
        else
            Evaluate(Row.OEq1, Word);
    end;

    local procedure S_OF_Eq1(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_Eq1(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OEq1, Format(Row.OEq1), Format(Row.OEq1, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OEq1, Format(Row.OEq1), Format(Row.OEq1, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_Eq1_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Eq1('', 0));
        Observer.Observe('space', U_OF_Eq1(' ', 0));
        Observer.Observe('two spaces', U_OF_Eq1('  ', 0));
        Observer.Observe('tab', U_OF_Eq1(Tab(), 0));
        Observer.Observe('xyz', U_OF_Eq1('xyz', 0));
        Observer.Observe('name Alpha', U_OF_Eq1('Alpha', 0));
        Observer.Observe('name lower Alpha', U_OF_Eq1('alpha', 0));
        Observer.Observe('ordinal 0', U_OF_Eq1('0', 0));
        Observer.Observe('ordinal 1', U_OF_Eq1('1', 0));
        Observer.Observe('ordinal 99', U_OF_Eq1('99', 0));
        Observer.Observe('ordinal -1', U_OF_Eq1('-1', 0));
        Observer.Expect('empty', 'rejected|0|Alpha|0');
        Observer.Expect('space', 'rejected|0|Alpha|0');
        Observer.Expect('two spaces', 'rejected|0|Alpha|0');
        Observer.Expect('tab', 'rejected|0|Alpha|0');
        Observer.Expect('xyz', 'rejected|0|Alpha|0');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|0|Alpha|0');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_Eq1_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Eq1(Observer, 'empty', '', 0);
        S_OF_Eq1(Observer, 'space', ' ', 0);
        S_OF_Eq1(Observer, 'two spaces', '  ', 0);
        S_OF_Eq1(Observer, 'tab', Tab(), 0);
        S_OF_Eq1(Observer, 'xyz', 'xyz', 0);
        S_OF_Eq1(Observer, 'name Alpha', 'Alpha', 0);
        S_OF_Eq1(Observer, 'name lower Alpha', 'alpha', 0);
        S_OF_Eq1(Observer, 'ordinal 0', '0', 0);
        S_OF_Eq1(Observer, 'ordinal 1', '1', 0);
        S_OF_Eq1(Observer, 'ordinal 99', '99', 0);
        S_OF_Eq1(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|0|Alpha|0');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|0|Alpha|0');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|0|Alpha|0');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|0|Alpha|0');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|0|Alpha|0');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|0|Alpha|0');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OF_Eq1_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Eq1('', 9));
        Observer.Observe('space', U_OF_Eq1(' ', 9));
        Observer.Observe('two spaces', U_OF_Eq1('  ', 9));
        Observer.Observe('tab', U_OF_Eq1(Tab(), 9));
        Observer.Observe('xyz', U_OF_Eq1('xyz', 9));
        Observer.Observe('name Alpha', U_OF_Eq1('Alpha', 9));
        Observer.Observe('name lower Alpha', U_OF_Eq1('alpha', 9));
        Observer.Observe('ordinal 0', U_OF_Eq1('0', 9));
        Observer.Observe('ordinal 1', U_OF_Eq1('1', 9));
        Observer.Observe('ordinal 99', U_OF_Eq1('99', 9));
        Observer.Observe('ordinal -1', U_OF_Eq1('-1', 9));
        Observer.Expect('empty', 'rejected|0|Alpha|0');
        Observer.Expect('space', 'rejected|0|Alpha|0');
        Observer.Expect('two spaces', 'rejected|0|Alpha|0');
        Observer.Expect('tab', 'rejected|0|Alpha|0');
        Observer.Expect('xyz', 'rejected|0|Alpha|0');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|0|Alpha|0');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_Eq1_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Eq1(Observer, 'empty', '', 9);
        S_OF_Eq1(Observer, 'space', ' ', 9);
        S_OF_Eq1(Observer, 'two spaces', '  ', 9);
        S_OF_Eq1(Observer, 'tab', Tab(), 9);
        S_OF_Eq1(Observer, 'xyz', 'xyz', 9);
        S_OF_Eq1(Observer, 'name Alpha', 'Alpha', 9);
        S_OF_Eq1(Observer, 'name lower Alpha', 'alpha', 9);
        S_OF_Eq1(Observer, 'ordinal 0', '0', 9);
        S_OF_Eq1(Observer, 'ordinal 1', '1', 9);
        S_OF_Eq1(Observer, 'ordinal 99', '99', 9);
        S_OF_Eq1(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|0|Alpha|0');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|0|Alpha|0');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|0|Alpha|0');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|0|Alpha|0');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|0|Alpha|0');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|1|1');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|0|Alpha|0');
        Observer.Verify();
    end;




    local procedure Start_OF_Eq2()
    begin
        Clear(Row);
        Row.OEq2 := 1;
    end;

    local procedure U_OF_Eq2(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_Eq2();
        if Fmt = 9 then
            Ok := Evaluate(Row.OEq2, Word, 9)
        else
            Ok := Evaluate(Row.OEq2, Word);
        
        exit(Show(Ok, Row.OEq2, Format(Row.OEq2), Format(Row.OEq2, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_Eq2(Word: Text; Fmt: Integer)
    begin
        Start_OF_Eq2();
        if Fmt = 9 then
            Evaluate(Row.OEq2, Word, 9)
        else
            Evaluate(Row.OEq2, Word);
    end;

    local procedure S_OF_Eq2(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_Eq2(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OEq2, Format(Row.OEq2), Format(Row.OEq2, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OEq2, Format(Row.OEq2), Format(Row.OEq2, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_Eq2_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Eq2('', 0));
        Observer.Observe('space', U_OF_Eq2(' ', 0));
        Observer.Observe('two spaces', U_OF_Eq2('  ', 0));
        Observer.Observe('tab', U_OF_Eq2(Tab(), 0));
        Observer.Observe('xyz', U_OF_Eq2('xyz', 0));
        Observer.Observe('name Alpha', U_OF_Eq2('Alpha', 0));
        Observer.Observe('name Beta', U_OF_Eq2('Beta', 0));
        Observer.Observe('name lower Alpha', U_OF_Eq2('alpha', 0));
        Observer.Observe('ordinal 0', U_OF_Eq2('0', 0));
        Observer.Observe('ordinal 1', U_OF_Eq2('1', 0));
        Observer.Observe('ordinal 2', U_OF_Eq2('2', 0));
        Observer.Observe('ordinal 99', U_OF_Eq2('99', 0));
        Observer.Observe('ordinal -1', U_OF_Eq2('-1', 0));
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
    procedure OEM_OF_Eq2_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Eq2(Observer, 'empty', '', 0);
        S_OF_Eq2(Observer, 'space', ' ', 0);
        S_OF_Eq2(Observer, 'two spaces', '  ', 0);
        S_OF_Eq2(Observer, 'tab', Tab(), 0);
        S_OF_Eq2(Observer, 'xyz', 'xyz', 0);
        S_OF_Eq2(Observer, 'name Alpha', 'Alpha', 0);
        S_OF_Eq2(Observer, 'name Beta', 'Beta', 0);
        S_OF_Eq2(Observer, 'name lower Alpha', 'alpha', 0);
        S_OF_Eq2(Observer, 'ordinal 0', '0', 0);
        S_OF_Eq2(Observer, 'ordinal 1', '1', 0);
        S_OF_Eq2(Observer, 'ordinal 2', '2', 0);
        S_OF_Eq2(Observer, 'ordinal 99', '99', 0);
        S_OF_Eq2(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_OF_Eq2_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Eq2('', 9));
        Observer.Observe('space', U_OF_Eq2(' ', 9));
        Observer.Observe('two spaces', U_OF_Eq2('  ', 9));
        Observer.Observe('tab', U_OF_Eq2(Tab(), 9));
        Observer.Observe('xyz', U_OF_Eq2('xyz', 9));
        Observer.Observe('name Alpha', U_OF_Eq2('Alpha', 9));
        Observer.Observe('name Beta', U_OF_Eq2('Beta', 9));
        Observer.Observe('name lower Alpha', U_OF_Eq2('alpha', 9));
        Observer.Observe('ordinal 0', U_OF_Eq2('0', 9));
        Observer.Observe('ordinal 1', U_OF_Eq2('1', 9));
        Observer.Observe('ordinal 2', U_OF_Eq2('2', 9));
        Observer.Observe('ordinal 99', U_OF_Eq2('99', 9));
        Observer.Observe('ordinal -1', U_OF_Eq2('-1', 9));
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
    procedure OEM_OF_Eq2_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Eq2(Observer, 'empty', '', 9);
        S_OF_Eq2(Observer, 'space', ' ', 9);
        S_OF_Eq2(Observer, 'two spaces', '  ', 9);
        S_OF_Eq2(Observer, 'tab', Tab(), 9);
        S_OF_Eq2(Observer, 'xyz', 'xyz', 9);
        S_OF_Eq2(Observer, 'name Alpha', 'Alpha', 9);
        S_OF_Eq2(Observer, 'name Beta', 'Beta', 9);
        S_OF_Eq2(Observer, 'name lower Alpha', 'alpha', 9);
        S_OF_Eq2(Observer, 'ordinal 0', '0', 9);
        S_OF_Eq2(Observer, 'ordinal 1', '1', 9);
        S_OF_Eq2(Observer, 'ordinal 2', '2', 9);
        S_OF_Eq2(Observer, 'ordinal 99', '99', 9);
        S_OF_Eq2(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_OF_Eq3()
    begin
        Clear(Row);
        Row.OEq3 := 2;
    end;

    local procedure U_OF_Eq3(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_Eq3();
        if Fmt = 9 then
            Ok := Evaluate(Row.OEq3, Word, 9)
        else
            Ok := Evaluate(Row.OEq3, Word);
        
        exit(Show(Ok, Row.OEq3, Format(Row.OEq3), Format(Row.OEq3, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_Eq3(Word: Text; Fmt: Integer)
    begin
        Start_OF_Eq3();
        if Fmt = 9 then
            Evaluate(Row.OEq3, Word, 9)
        else
            Evaluate(Row.OEq3, Word);
    end;

    local procedure S_OF_Eq3(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_Eq3(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OEq3, Format(Row.OEq3), Format(Row.OEq3, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OEq3, Format(Row.OEq3), Format(Row.OEq3, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_Eq3_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Eq3('', 0));
        Observer.Observe('space', U_OF_Eq3(' ', 0));
        Observer.Observe('two spaces', U_OF_Eq3('  ', 0));
        Observer.Observe('tab', U_OF_Eq3(Tab(), 0));
        Observer.Observe('xyz', U_OF_Eq3('xyz', 0));
        Observer.Observe('name Alpha', U_OF_Eq3('Alpha', 0));
        Observer.Observe('name Beta', U_OF_Eq3('Beta', 0));
        Observer.Observe('name Gamma', U_OF_Eq3('Gamma', 0));
        Observer.Observe('name lower Alpha', U_OF_Eq3('alpha', 0));
        Observer.Observe('ordinal 0', U_OF_Eq3('0', 0));
        Observer.Observe('ordinal 1', U_OF_Eq3('1', 0));
        Observer.Observe('ordinal 2', U_OF_Eq3('2', 0));
        Observer.Observe('ordinal 3', U_OF_Eq3('3', 0));
        Observer.Observe('ordinal 99', U_OF_Eq3('99', 0));
        Observer.Observe('ordinal -1', U_OF_Eq3('-1', 0));
        Observer.Expect('empty', 'rejected|2|Gamma|2');
        Observer.Expect('space', 'rejected|2|Gamma|2');
        Observer.Expect('two spaces', 'rejected|2|Gamma|2');
        Observer.Expect('tab', 'rejected|2|Gamma|2');
        Observer.Expect('xyz', 'rejected|2|Gamma|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Gamma|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_Eq3_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Eq3(Observer, 'empty', '', 0);
        S_OF_Eq3(Observer, 'space', ' ', 0);
        S_OF_Eq3(Observer, 'two spaces', '  ', 0);
        S_OF_Eq3(Observer, 'tab', Tab(), 0);
        S_OF_Eq3(Observer, 'xyz', 'xyz', 0);
        S_OF_Eq3(Observer, 'name Alpha', 'Alpha', 0);
        S_OF_Eq3(Observer, 'name Beta', 'Beta', 0);
        S_OF_Eq3(Observer, 'name Gamma', 'Gamma', 0);
        S_OF_Eq3(Observer, 'name lower Alpha', 'alpha', 0);
        S_OF_Eq3(Observer, 'ordinal 0', '0', 0);
        S_OF_Eq3(Observer, 'ordinal 1', '1', 0);
        S_OF_Eq3(Observer, 'ordinal 2', '2', 0);
        S_OF_Eq3(Observer, 'ordinal 3', '3', 0);
        S_OF_Eq3(Observer, 'ordinal 99', '99', 0);
        S_OF_Eq3(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|Gamma|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|Gamma|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|Gamma|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|Gamma|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Gamma|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Gamma|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OF_Eq3_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Eq3('', 9));
        Observer.Observe('space', U_OF_Eq3(' ', 9));
        Observer.Observe('two spaces', U_OF_Eq3('  ', 9));
        Observer.Observe('tab', U_OF_Eq3(Tab(), 9));
        Observer.Observe('xyz', U_OF_Eq3('xyz', 9));
        Observer.Observe('name Alpha', U_OF_Eq3('Alpha', 9));
        Observer.Observe('name Beta', U_OF_Eq3('Beta', 9));
        Observer.Observe('name Gamma', U_OF_Eq3('Gamma', 9));
        Observer.Observe('name lower Alpha', U_OF_Eq3('alpha', 9));
        Observer.Observe('ordinal 0', U_OF_Eq3('0', 9));
        Observer.Observe('ordinal 1', U_OF_Eq3('1', 9));
        Observer.Observe('ordinal 2', U_OF_Eq3('2', 9));
        Observer.Observe('ordinal 3', U_OF_Eq3('3', 9));
        Observer.Observe('ordinal 99', U_OF_Eq3('99', 9));
        Observer.Observe('ordinal -1', U_OF_Eq3('-1', 9));
        Observer.Expect('empty', 'rejected|2|Gamma|2');
        Observer.Expect('space', 'rejected|2|Gamma|2');
        Observer.Expect('two spaces', 'rejected|2|Gamma|2');
        Observer.Expect('tab', 'rejected|2|Gamma|2');
        Observer.Expect('xyz', 'rejected|2|Gamma|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|Gamma|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_Eq3_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Eq3(Observer, 'empty', '', 9);
        S_OF_Eq3(Observer, 'space', ' ', 9);
        S_OF_Eq3(Observer, 'two spaces', '  ', 9);
        S_OF_Eq3(Observer, 'tab', Tab(), 9);
        S_OF_Eq3(Observer, 'xyz', 'xyz', 9);
        S_OF_Eq3(Observer, 'name Alpha', 'Alpha', 9);
        S_OF_Eq3(Observer, 'name Beta', 'Beta', 9);
        S_OF_Eq3(Observer, 'name Gamma', 'Gamma', 9);
        S_OF_Eq3(Observer, 'name lower Alpha', 'alpha', 9);
        S_OF_Eq3(Observer, 'ordinal 0', '0', 9);
        S_OF_Eq3(Observer, 'ordinal 1', '1', 9);
        S_OF_Eq3(Observer, 'ordinal 2', '2', 9);
        S_OF_Eq3(Observer, 'ordinal 3', '3', 9);
        S_OF_Eq3(Observer, 'ordinal 99', '99', 9);
        S_OF_Eq3(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|Gamma|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|Gamma|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|Gamma|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|Gamma|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|Gamma|2');
        Observer.Expect('name Alpha', 'ok|0|Alpha|0');
        Observer.Expect('name Beta', 'ok|1|Beta|1');
        Observer.Expect('name Gamma', 'ok|2|Gamma|2');
        Observer.Expect('name lower Alpha', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 0', 'ok|0|Alpha|0');
        Observer.Expect('ordinal 1', 'ok|1|Beta|1');
        Observer.Expect('ordinal 2', 'ok|2|Gamma|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Alpha,Beta,Gamma');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|Gamma|2');
        Observer.Verify();
    end;




    local procedure Start_OF_OneTwo()
    begin
        Clear(Row);
        Row.OOneTwo := 1;
    end;

    local procedure U_OF_OneTwo(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_OneTwo();
        if Fmt = 9 then
            Ok := Evaluate(Row.OOneTwo, Word, 9)
        else
            Ok := Evaluate(Row.OOneTwo, Word);
        
        exit(Show(Ok, Row.OOneTwo, Format(Row.OOneTwo), Format(Row.OOneTwo, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_OneTwo(Word: Text; Fmt: Integer)
    begin
        Start_OF_OneTwo();
        if Fmt = 9 then
            Evaluate(Row.OOneTwo, Word, 9)
        else
            Evaluate(Row.OOneTwo, Word);
    end;

    local procedure S_OF_OneTwo(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_OneTwo(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OOneTwo, Format(Row.OOneTwo), Format(Row.OOneTwo, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OOneTwo, Format(Row.OOneTwo), Format(Row.OOneTwo, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_OneTwo_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_OneTwo('', 0));
        Observer.Observe('space', U_OF_OneTwo(' ', 0));
        Observer.Observe('two spaces', U_OF_OneTwo('  ', 0));
        Observer.Observe('tab', U_OF_OneTwo(Tab(), 0));
        Observer.Observe('xyz', U_OF_OneTwo('xyz', 0));
        Observer.Observe('name One', U_OF_OneTwo('One', 0));
        Observer.Observe('name Two', U_OF_OneTwo('Two', 0));
        Observer.Observe('name lower One', U_OF_OneTwo('one', 0));
        Observer.Observe('ordinal 0', U_OF_OneTwo('0', 0));
        Observer.Observe('ordinal 1', U_OF_OneTwo('1', 0));
        Observer.Observe('ordinal 2', U_OF_OneTwo('2', 0));
        Observer.Observe('ordinal 99', U_OF_OneTwo('99', 0));
        Observer.Observe('ordinal -1', U_OF_OneTwo('-1', 0));
        Observer.Expect('empty', 'rejected|1|Two|1');
        Observer.Expect('space', 'rejected|1|Two|1');
        Observer.Expect('two spaces', 'rejected|1|Two|1');
        Observer.Expect('tab', 'rejected|1|Two|1');
        Observer.Expect('xyz', 'rejected|1|Two|1');
        Observer.Expect('name One', 'ok|0|One|0');
        Observer.Expect('name Two', 'ok|1|Two|1');
        Observer.Expect('name lower One', 'ok|0|One|0');
        Observer.Expect('ordinal 0', 'ok|0|One|0');
        Observer.Expect('ordinal 1', 'ok|1|Two|1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Two|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_OneTwo_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_OneTwo(Observer, 'empty', '', 0);
        S_OF_OneTwo(Observer, 'space', ' ', 0);
        S_OF_OneTwo(Observer, 'two spaces', '  ', 0);
        S_OF_OneTwo(Observer, 'tab', Tab(), 0);
        S_OF_OneTwo(Observer, 'xyz', 'xyz', 0);
        S_OF_OneTwo(Observer, 'name One', 'One', 0);
        S_OF_OneTwo(Observer, 'name Two', 'Two', 0);
        S_OF_OneTwo(Observer, 'name lower One', 'one', 0);
        S_OF_OneTwo(Observer, 'ordinal 0', '0', 0);
        S_OF_OneTwo(Observer, 'ordinal 1', '1', 0);
        S_OF_OneTwo(Observer, 'ordinal 2', '2', 0);
        S_OF_OneTwo(Observer, 'ordinal 99', '99', 0);
        S_OF_OneTwo(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: One,Two');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|1|Two|1');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: One,Two');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|1|Two|1');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: One,Two');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|1|Two|1');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: One,Two');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|1|Two|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: One,Two');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Two|1');
        Observer.Expect('name One', 'ok|0|One|0');
        Observer.Expect('name Two', 'ok|1|Two|1');
        Observer.Expect('name lower One', 'ok|0|One|0');
        Observer.Expect('ordinal 0', 'ok|0|One|0');
        Observer.Expect('ordinal 1', 'ok|1|Two|1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: One,Two');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Two|1');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OF_OneTwo_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_OneTwo('', 9));
        Observer.Observe('space', U_OF_OneTwo(' ', 9));
        Observer.Observe('two spaces', U_OF_OneTwo('  ', 9));
        Observer.Observe('tab', U_OF_OneTwo(Tab(), 9));
        Observer.Observe('xyz', U_OF_OneTwo('xyz', 9));
        Observer.Observe('name One', U_OF_OneTwo('One', 9));
        Observer.Observe('name Two', U_OF_OneTwo('Two', 9));
        Observer.Observe('name lower One', U_OF_OneTwo('one', 9));
        Observer.Observe('ordinal 0', U_OF_OneTwo('0', 9));
        Observer.Observe('ordinal 1', U_OF_OneTwo('1', 9));
        Observer.Observe('ordinal 2', U_OF_OneTwo('2', 9));
        Observer.Observe('ordinal 99', U_OF_OneTwo('99', 9));
        Observer.Observe('ordinal -1', U_OF_OneTwo('-1', 9));
        Observer.Expect('empty', 'rejected|1|Two|1');
        Observer.Expect('space', 'rejected|1|Two|1');
        Observer.Expect('two spaces', 'rejected|1|Two|1');
        Observer.Expect('tab', 'rejected|1|Two|1');
        Observer.Expect('xyz', 'rejected|1|Two|1');
        Observer.Expect('name One', 'ok|0|One|0');
        Observer.Expect('name Two', 'ok|1|Two|1');
        Observer.Expect('name lower One', 'ok|0|One|0');
        Observer.Expect('ordinal 0', 'ok|0|One|0');
        Observer.Expect('ordinal 1', 'ok|1|Two|1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|1|Two|1');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_OneTwo_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_OneTwo(Observer, 'empty', '', 9);
        S_OF_OneTwo(Observer, 'space', ' ', 9);
        S_OF_OneTwo(Observer, 'two spaces', '  ', 9);
        S_OF_OneTwo(Observer, 'tab', Tab(), 9);
        S_OF_OneTwo(Observer, 'xyz', 'xyz', 9);
        S_OF_OneTwo(Observer, 'name One', 'One', 9);
        S_OF_OneTwo(Observer, 'name Two', 'Two', 9);
        S_OF_OneTwo(Observer, 'name lower One', 'one', 9);
        S_OF_OneTwo(Observer, 'ordinal 0', '0', 9);
        S_OF_OneTwo(Observer, 'ordinal 1', '1', 9);
        S_OF_OneTwo(Observer, 'ordinal 2', '2', 9);
        S_OF_OneTwo(Observer, 'ordinal 99', '99', 9);
        S_OF_OneTwo(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: One,Two');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|1|Two|1');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: One,Two');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|1|Two|1');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: One,Two');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|1|Two|1');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: One,Two');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|1|Two|1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: One,Two');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|1|Two|1');
        Observer.Expect('name One', 'ok|0|One|0');
        Observer.Expect('name Two', 'ok|1|Two|1');
        Observer.Expect('name lower One', 'ok|0|One|0');
        Observer.Expect('ordinal 0', 'ok|0|One|0');
        Observer.Expect('ordinal 1', 'ok|1|Two|1');
        Observer.Expect('ordinal 2', 'ok|2|2|2');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: One,Two');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|1|Two|1');
        Observer.Verify();
    end;




    local procedure Start_OF_Reporter()
    begin
        Clear(Row);
        Row.OReporter := 5;
    end;

    local procedure U_OF_Reporter(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_Reporter();
        if Fmt = 9 then
            Ok := Evaluate(Row.OReporter, Word, 9)
        else
            Ok := Evaluate(Row.OReporter, Word);
        
        exit(Show(Ok, Row.OReporter, Format(Row.OReporter), Format(Row.OReporter, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_Reporter(Word: Text; Fmt: Integer)
    begin
        Start_OF_Reporter();
        if Fmt = 9 then
            Evaluate(Row.OReporter, Word, 9)
        else
            Evaluate(Row.OReporter, Word);
    end;

    local procedure S_OF_Reporter(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_Reporter(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OReporter, Format(Row.OReporter), Format(Row.OReporter, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OReporter, Format(Row.OReporter), Format(Row.OReporter, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_Reporter_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Reporter('', 0));
        Observer.Observe('space', U_OF_Reporter(' ', 0));
        Observer.Observe('two spaces', U_OF_Reporter('  ', 0));
        Observer.Observe('tab', U_OF_Reporter(Tab(), 0));
        Observer.Observe('xyz', U_OF_Reporter('xyz', 0));
        Observer.Observe('name First', U_OF_Reporter('First', 0));
        Observer.Observe('name Second', U_OF_Reporter('Second', 0));
        Observer.Observe('name Third', U_OF_Reporter('Third', 0));
        Observer.Observe('name lower First', U_OF_Reporter('first', 0));
        Observer.Observe('caption First one', U_OF_Reporter('First one', 0));
        Observer.Observe('caption Second one', U_OF_Reporter('Second one', 0));
        Observer.Observe('caption Third one', U_OF_Reporter('Third one', 0));
        Observer.Observe('ordinal 0', U_OF_Reporter('0', 0));
        Observer.Observe('ordinal 1', U_OF_Reporter('1', 0));
        Observer.Observe('ordinal 2', U_OF_Reporter('2', 0));
        Observer.Observe('ordinal 3', U_OF_Reporter('3', 0));
        Observer.Observe('ordinal 4', U_OF_Reporter('4', 0));
        Observer.Observe('ordinal 5', U_OF_Reporter('5', 0));
        Observer.Observe('ordinal 6', U_OF_Reporter('6', 0));
        Observer.Observe('ordinal 99', U_OF_Reporter('99', 0));
        Observer.Observe('ordinal -1', U_OF_Reporter('-1', 0));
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
    procedure OEM_OF_Reporter_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Reporter(Observer, 'empty', '', 0);
        S_OF_Reporter(Observer, 'space', ' ', 0);
        S_OF_Reporter(Observer, 'two spaces', '  ', 0);
        S_OF_Reporter(Observer, 'tab', Tab(), 0);
        S_OF_Reporter(Observer, 'xyz', 'xyz', 0);
        S_OF_Reporter(Observer, 'name First', 'First', 0);
        S_OF_Reporter(Observer, 'name Second', 'Second', 0);
        S_OF_Reporter(Observer, 'name Third', 'Third', 0);
        S_OF_Reporter(Observer, 'name lower First', 'first', 0);
        S_OF_Reporter(Observer, 'caption First one', 'First one', 0);
        S_OF_Reporter(Observer, 'caption Second one', 'Second one', 0);
        S_OF_Reporter(Observer, 'caption Third one', 'Third one', 0);
        S_OF_Reporter(Observer, 'ordinal 0', '0', 0);
        S_OF_Reporter(Observer, 'ordinal 1', '1', 0);
        S_OF_Reporter(Observer, 'ordinal 2', '2', 0);
        S_OF_Reporter(Observer, 'ordinal 3', '3', 0);
        S_OF_Reporter(Observer, 'ordinal 4', '4', 0);
        S_OF_Reporter(Observer, 'ordinal 5', '5', 0);
        S_OF_Reporter(Observer, 'ordinal 6', '6', 0);
        S_OF_Reporter(Observer, 'ordinal 99', '99', 0);
        S_OF_Reporter(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_OF_Reporter_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_Reporter('', 9));
        Observer.Observe('space', U_OF_Reporter(' ', 9));
        Observer.Observe('two spaces', U_OF_Reporter('  ', 9));
        Observer.Observe('tab', U_OF_Reporter(Tab(), 9));
        Observer.Observe('xyz', U_OF_Reporter('xyz', 9));
        Observer.Observe('name First', U_OF_Reporter('First', 9));
        Observer.Observe('name Second', U_OF_Reporter('Second', 9));
        Observer.Observe('name Third', U_OF_Reporter('Third', 9));
        Observer.Observe('name lower First', U_OF_Reporter('first', 9));
        Observer.Observe('caption First one', U_OF_Reporter('First one', 9));
        Observer.Observe('caption Second one', U_OF_Reporter('Second one', 9));
        Observer.Observe('caption Third one', U_OF_Reporter('Third one', 9));
        Observer.Observe('ordinal 0', U_OF_Reporter('0', 9));
        Observer.Observe('ordinal 1', U_OF_Reporter('1', 9));
        Observer.Observe('ordinal 2', U_OF_Reporter('2', 9));
        Observer.Observe('ordinal 3', U_OF_Reporter('3', 9));
        Observer.Observe('ordinal 4', U_OF_Reporter('4', 9));
        Observer.Observe('ordinal 5', U_OF_Reporter('5', 9));
        Observer.Observe('ordinal 6', U_OF_Reporter('6', 9));
        Observer.Observe('ordinal 99', U_OF_Reporter('99', 9));
        Observer.Observe('ordinal -1', U_OF_Reporter('-1', 9));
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
    procedure OEM_OF_Reporter_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_Reporter(Observer, 'empty', '', 9);
        S_OF_Reporter(Observer, 'space', ' ', 9);
        S_OF_Reporter(Observer, 'two spaces', '  ', 9);
        S_OF_Reporter(Observer, 'tab', Tab(), 9);
        S_OF_Reporter(Observer, 'xyz', 'xyz', 9);
        S_OF_Reporter(Observer, 'name First', 'First', 9);
        S_OF_Reporter(Observer, 'name Second', 'Second', 9);
        S_OF_Reporter(Observer, 'name Third', 'Third', 9);
        S_OF_Reporter(Observer, 'name lower First', 'first', 9);
        S_OF_Reporter(Observer, 'caption First one', 'First one', 9);
        S_OF_Reporter(Observer, 'caption Second one', 'Second one', 9);
        S_OF_Reporter(Observer, 'caption Third one', 'Third one', 9);
        S_OF_Reporter(Observer, 'ordinal 0', '0', 9);
        S_OF_Reporter(Observer, 'ordinal 1', '1', 9);
        S_OF_Reporter(Observer, 'ordinal 2', '2', 9);
        S_OF_Reporter(Observer, 'ordinal 3', '3', 9);
        S_OF_Reporter(Observer, 'ordinal 4', '4', 9);
        S_OF_Reporter(Observer, 'ordinal 5', '5', 9);
        S_OF_Reporter(Observer, 'ordinal 6', '6', 9);
        S_OF_Reporter(Observer, 'ordinal 99', '99', 9);
        S_OF_Reporter(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_OF_ReporterML()
    begin
        Clear(Row);
        Row.OReporterML := 5;
    end;

    local procedure U_OF_ReporterML(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_ReporterML();
        if Fmt = 9 then
            Ok := Evaluate(Row.OReporterML, Word, 9)
        else
            Ok := Evaluate(Row.OReporterML, Word);
        
        exit(Show(Ok, Row.OReporterML, Format(Row.OReporterML), Format(Row.OReporterML, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_ReporterML(Word: Text; Fmt: Integer)
    begin
        Start_OF_ReporterML();
        if Fmt = 9 then
            Evaluate(Row.OReporterML, Word, 9)
        else
            Evaluate(Row.OReporterML, Word);
    end;

    local procedure S_OF_ReporterML(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_ReporterML(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OReporterML, Format(Row.OReporterML), Format(Row.OReporterML, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OReporterML, Format(Row.OReporterML), Format(Row.OReporterML, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_ReporterML_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_ReporterML('', 0));
        Observer.Observe('space', U_OF_ReporterML(' ', 0));
        Observer.Observe('two spaces', U_OF_ReporterML('  ', 0));
        Observer.Observe('tab', U_OF_ReporterML(Tab(), 0));
        Observer.Observe('xyz', U_OF_ReporterML('xyz', 0));
        Observer.Observe('name First', U_OF_ReporterML('First', 0));
        Observer.Observe('name Second', U_OF_ReporterML('Second', 0));
        Observer.Observe('name Third', U_OF_ReporterML('Third', 0));
        Observer.Observe('name lower First', U_OF_ReporterML('first', 0));
        Observer.Observe('caption First one', U_OF_ReporterML('First one', 0));
        Observer.Observe('caption Second one', U_OF_ReporterML('Second one', 0));
        Observer.Observe('caption Third one', U_OF_ReporterML('Third one', 0));
        Observer.Observe('ordinal 0', U_OF_ReporterML('0', 0));
        Observer.Observe('ordinal 1', U_OF_ReporterML('1', 0));
        Observer.Observe('ordinal 2', U_OF_ReporterML('2', 0));
        Observer.Observe('ordinal 3', U_OF_ReporterML('3', 0));
        Observer.Observe('ordinal 4', U_OF_ReporterML('4', 0));
        Observer.Observe('ordinal 5', U_OF_ReporterML('5', 0));
        Observer.Observe('ordinal 6', U_OF_ReporterML('6', 0));
        Observer.Observe('ordinal 99', U_OF_ReporterML('99', 0));
        Observer.Observe('ordinal -1', U_OF_ReporterML('-1', 0));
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
    procedure OEM_OF_ReporterML_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_ReporterML(Observer, 'empty', '', 0);
        S_OF_ReporterML(Observer, 'space', ' ', 0);
        S_OF_ReporterML(Observer, 'two spaces', '  ', 0);
        S_OF_ReporterML(Observer, 'tab', Tab(), 0);
        S_OF_ReporterML(Observer, 'xyz', 'xyz', 0);
        S_OF_ReporterML(Observer, 'name First', 'First', 0);
        S_OF_ReporterML(Observer, 'name Second', 'Second', 0);
        S_OF_ReporterML(Observer, 'name Third', 'Third', 0);
        S_OF_ReporterML(Observer, 'name lower First', 'first', 0);
        S_OF_ReporterML(Observer, 'caption First one', 'First one', 0);
        S_OF_ReporterML(Observer, 'caption Second one', 'Second one', 0);
        S_OF_ReporterML(Observer, 'caption Third one', 'Third one', 0);
        S_OF_ReporterML(Observer, 'ordinal 0', '0', 0);
        S_OF_ReporterML(Observer, 'ordinal 1', '1', 0);
        S_OF_ReporterML(Observer, 'ordinal 2', '2', 0);
        S_OF_ReporterML(Observer, 'ordinal 3', '3', 0);
        S_OF_ReporterML(Observer, 'ordinal 4', '4', 0);
        S_OF_ReporterML(Observer, 'ordinal 5', '5', 0);
        S_OF_ReporterML(Observer, 'ordinal 6', '6', 0);
        S_OF_ReporterML(Observer, 'ordinal 99', '99', 0);
        S_OF_ReporterML(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_OF_ReporterML_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_ReporterML('', 9));
        Observer.Observe('space', U_OF_ReporterML(' ', 9));
        Observer.Observe('two spaces', U_OF_ReporterML('  ', 9));
        Observer.Observe('tab', U_OF_ReporterML(Tab(), 9));
        Observer.Observe('xyz', U_OF_ReporterML('xyz', 9));
        Observer.Observe('name First', U_OF_ReporterML('First', 9));
        Observer.Observe('name Second', U_OF_ReporterML('Second', 9));
        Observer.Observe('name Third', U_OF_ReporterML('Third', 9));
        Observer.Observe('name lower First', U_OF_ReporterML('first', 9));
        Observer.Observe('caption First one', U_OF_ReporterML('First one', 9));
        Observer.Observe('caption Second one', U_OF_ReporterML('Second one', 9));
        Observer.Observe('caption Third one', U_OF_ReporterML('Third one', 9));
        Observer.Observe('ordinal 0', U_OF_ReporterML('0', 9));
        Observer.Observe('ordinal 1', U_OF_ReporterML('1', 9));
        Observer.Observe('ordinal 2', U_OF_ReporterML('2', 9));
        Observer.Observe('ordinal 3', U_OF_ReporterML('3', 9));
        Observer.Observe('ordinal 4', U_OF_ReporterML('4', 9));
        Observer.Observe('ordinal 5', U_OF_ReporterML('5', 9));
        Observer.Observe('ordinal 6', U_OF_ReporterML('6', 9));
        Observer.Observe('ordinal 99', U_OF_ReporterML('99', 9));
        Observer.Observe('ordinal -1', U_OF_ReporterML('-1', 9));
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
    procedure OEM_OF_ReporterML_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_ReporterML(Observer, 'empty', '', 9);
        S_OF_ReporterML(Observer, 'space', ' ', 9);
        S_OF_ReporterML(Observer, 'two spaces', '  ', 9);
        S_OF_ReporterML(Observer, 'tab', Tab(), 9);
        S_OF_ReporterML(Observer, 'xyz', 'xyz', 9);
        S_OF_ReporterML(Observer, 'name First', 'First', 9);
        S_OF_ReporterML(Observer, 'name Second', 'Second', 9);
        S_OF_ReporterML(Observer, 'name Third', 'Third', 9);
        S_OF_ReporterML(Observer, 'name lower First', 'first', 9);
        S_OF_ReporterML(Observer, 'caption First one', 'First one', 9);
        S_OF_ReporterML(Observer, 'caption Second one', 'Second one', 9);
        S_OF_ReporterML(Observer, 'caption Third one', 'Third one', 9);
        S_OF_ReporterML(Observer, 'ordinal 0', '0', 9);
        S_OF_ReporterML(Observer, 'ordinal 1', '1', 9);
        S_OF_ReporterML(Observer, 'ordinal 2', '2', 9);
        S_OF_ReporterML(Observer, 'ordinal 3', '3', 9);
        S_OF_ReporterML(Observer, 'ordinal 4', '4', 9);
        S_OF_ReporterML(Observer, 'ordinal 5', '5', 9);
        S_OF_ReporterML(Observer, 'ordinal 6', '6', 9);
        S_OF_ReporterML(Observer, 'ordinal 99', '99', 9);
        S_OF_ReporterML(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_OF_FirstEmpty()
    begin
        Clear(Row);
        Row.OFirstEmpty := 2;
    end;

    local procedure U_OF_FirstEmpty(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_FirstEmpty();
        if Fmt = 9 then
            Ok := Evaluate(Row.OFirstEmpty, Word, 9)
        else
            Ok := Evaluate(Row.OFirstEmpty, Word);
        
        exit(Show(Ok, Row.OFirstEmpty, Format(Row.OFirstEmpty), Format(Row.OFirstEmpty, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_FirstEmpty(Word: Text; Fmt: Integer)
    begin
        Start_OF_FirstEmpty();
        if Fmt = 9 then
            Evaluate(Row.OFirstEmpty, Word, 9)
        else
            Evaluate(Row.OFirstEmpty, Word);
    end;

    local procedure S_OF_FirstEmpty(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_FirstEmpty(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OFirstEmpty, Format(Row.OFirstEmpty), Format(Row.OFirstEmpty, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OFirstEmpty, Format(Row.OFirstEmpty), Format(Row.OFirstEmpty, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_FirstEmpty_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_FirstEmpty('', 0));
        Observer.Observe('space', U_OF_FirstEmpty(' ', 0));
        Observer.Observe('two spaces', U_OF_FirstEmpty('  ', 0));
        Observer.Observe('tab', U_OF_FirstEmpty(Tab(), 0));
        Observer.Observe('xyz', U_OF_FirstEmpty('xyz', 0));
        Observer.Observe('name A', U_OF_FirstEmpty('A', 0));
        Observer.Observe('name B', U_OF_FirstEmpty('B', 0));
        Observer.Observe('name lower A', U_OF_FirstEmpty('a', 0));
        Observer.Observe('caption A cap', U_OF_FirstEmpty('A cap', 0));
        Observer.Observe('caption B cap', U_OF_FirstEmpty('B cap', 0));
        Observer.Observe('ordinal 0', U_OF_FirstEmpty('0', 0));
        Observer.Observe('ordinal 1', U_OF_FirstEmpty('1', 0));
        Observer.Observe('ordinal 2', U_OF_FirstEmpty('2', 0));
        Observer.Observe('ordinal 3', U_OF_FirstEmpty('3', 0));
        Observer.Observe('ordinal 99', U_OF_FirstEmpty('99', 0));
        Observer.Observe('ordinal -1', U_OF_FirstEmpty('-1', 0));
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
    procedure OEM_OF_FirstEmpty_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_FirstEmpty(Observer, 'empty', '', 0);
        S_OF_FirstEmpty(Observer, 'space', ' ', 0);
        S_OF_FirstEmpty(Observer, 'two spaces', '  ', 0);
        S_OF_FirstEmpty(Observer, 'tab', Tab(), 0);
        S_OF_FirstEmpty(Observer, 'xyz', 'xyz', 0);
        S_OF_FirstEmpty(Observer, 'name A', 'A', 0);
        S_OF_FirstEmpty(Observer, 'name B', 'B', 0);
        S_OF_FirstEmpty(Observer, 'name lower A', 'a', 0);
        S_OF_FirstEmpty(Observer, 'caption A cap', 'A cap', 0);
        S_OF_FirstEmpty(Observer, 'caption B cap', 'B cap', 0);
        S_OF_FirstEmpty(Observer, 'ordinal 0', '0', 0);
        S_OF_FirstEmpty(Observer, 'ordinal 1', '1', 0);
        S_OF_FirstEmpty(Observer, 'ordinal 2', '2', 0);
        S_OF_FirstEmpty(Observer, 'ordinal 3', '3', 0);
        S_OF_FirstEmpty(Observer, 'ordinal 99', '99', 0);
        S_OF_FirstEmpty(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_OF_FirstEmpty_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_FirstEmpty('', 9));
        Observer.Observe('space', U_OF_FirstEmpty(' ', 9));
        Observer.Observe('two spaces', U_OF_FirstEmpty('  ', 9));
        Observer.Observe('tab', U_OF_FirstEmpty(Tab(), 9));
        Observer.Observe('xyz', U_OF_FirstEmpty('xyz', 9));
        Observer.Observe('name A', U_OF_FirstEmpty('A', 9));
        Observer.Observe('name B', U_OF_FirstEmpty('B', 9));
        Observer.Observe('name lower A', U_OF_FirstEmpty('a', 9));
        Observer.Observe('caption A cap', U_OF_FirstEmpty('A cap', 9));
        Observer.Observe('caption B cap', U_OF_FirstEmpty('B cap', 9));
        Observer.Observe('ordinal 0', U_OF_FirstEmpty('0', 9));
        Observer.Observe('ordinal 1', U_OF_FirstEmpty('1', 9));
        Observer.Observe('ordinal 2', U_OF_FirstEmpty('2', 9));
        Observer.Observe('ordinal 3', U_OF_FirstEmpty('3', 9));
        Observer.Observe('ordinal 99', U_OF_FirstEmpty('99', 9));
        Observer.Observe('ordinal -1', U_OF_FirstEmpty('-1', 9));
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
    procedure OEM_OF_FirstEmpty_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_FirstEmpty(Observer, 'empty', '', 9);
        S_OF_FirstEmpty(Observer, 'space', ' ', 9);
        S_OF_FirstEmpty(Observer, 'two spaces', '  ', 9);
        S_OF_FirstEmpty(Observer, 'tab', Tab(), 9);
        S_OF_FirstEmpty(Observer, 'xyz', 'xyz', 9);
        S_OF_FirstEmpty(Observer, 'name A', 'A', 9);
        S_OF_FirstEmpty(Observer, 'name B', 'B', 9);
        S_OF_FirstEmpty(Observer, 'name lower A', 'a', 9);
        S_OF_FirstEmpty(Observer, 'caption A cap', 'A cap', 9);
        S_OF_FirstEmpty(Observer, 'caption B cap', 'B cap', 9);
        S_OF_FirstEmpty(Observer, 'ordinal 0', '0', 9);
        S_OF_FirstEmpty(Observer, 'ordinal 1', '1', 9);
        S_OF_FirstEmpty(Observer, 'ordinal 2', '2', 9);
        S_OF_FirstEmpty(Observer, 'ordinal 3', '3', 9);
        S_OF_FirstEmpty(Observer, 'ordinal 99', '99', 9);
        S_OF_FirstEmpty(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_OF_EmptyNamedCap()
    begin
        Clear(Row);
        Row.OEmptyNamedCap := 2;
    end;

    local procedure U_OF_EmptyNamedCap(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_EmptyNamedCap();
        if Fmt = 9 then
            Ok := Evaluate(Row.OEmptyNamedCap, Word, 9)
        else
            Ok := Evaluate(Row.OEmptyNamedCap, Word);
        
        exit(Show(Ok, Row.OEmptyNamedCap, Format(Row.OEmptyNamedCap), Format(Row.OEmptyNamedCap, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_EmptyNamedCap(Word: Text; Fmt: Integer)
    begin
        Start_OF_EmptyNamedCap();
        if Fmt = 9 then
            Evaluate(Row.OEmptyNamedCap, Word, 9)
        else
            Evaluate(Row.OEmptyNamedCap, Word);
    end;

    local procedure S_OF_EmptyNamedCap(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_EmptyNamedCap(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OEmptyNamedCap, Format(Row.OEmptyNamedCap), Format(Row.OEmptyNamedCap, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OEmptyNamedCap, Format(Row.OEmptyNamedCap), Format(Row.OEmptyNamedCap, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_EmptyNamedCap_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_EmptyNamedCap('', 0));
        Observer.Observe('space', U_OF_EmptyNamedCap(' ', 0));
        Observer.Observe('two spaces', U_OF_EmptyNamedCap('  ', 0));
        Observer.Observe('tab', U_OF_EmptyNamedCap(Tab(), 0));
        Observer.Observe('xyz', U_OF_EmptyNamedCap('xyz', 0));
        Observer.Observe('name A', U_OF_EmptyNamedCap('A', 0));
        Observer.Observe('name B', U_OF_EmptyNamedCap('B', 0));
        Observer.Observe('name lower A', U_OF_EmptyNamedCap('a', 0));
        Observer.Observe('caption Blank0', U_OF_EmptyNamedCap('Blank0', 0));
        Observer.Observe('caption A cap', U_OF_EmptyNamedCap('A cap', 0));
        Observer.Observe('caption B cap', U_OF_EmptyNamedCap('B cap', 0));
        Observer.Observe('ordinal 0', U_OF_EmptyNamedCap('0', 0));
        Observer.Observe('ordinal 1', U_OF_EmptyNamedCap('1', 0));
        Observer.Observe('ordinal 2', U_OF_EmptyNamedCap('2', 0));
        Observer.Observe('ordinal 3', U_OF_EmptyNamedCap('3', 0));
        Observer.Observe('ordinal 99', U_OF_EmptyNamedCap('99', 0));
        Observer.Observe('ordinal -1', U_OF_EmptyNamedCap('-1', 0));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption Blank0', 'ok|0|Blank0|0');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Blank0|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_EmptyNamedCap_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_EmptyNamedCap(Observer, 'empty', '', 0);
        S_OF_EmptyNamedCap(Observer, 'space', ' ', 0);
        S_OF_EmptyNamedCap(Observer, 'two spaces', '  ', 0);
        S_OF_EmptyNamedCap(Observer, 'tab', Tab(), 0);
        S_OF_EmptyNamedCap(Observer, 'xyz', 'xyz', 0);
        S_OF_EmptyNamedCap(Observer, 'name A', 'A', 0);
        S_OF_EmptyNamedCap(Observer, 'name B', 'B', 0);
        S_OF_EmptyNamedCap(Observer, 'name lower A', 'a', 0);
        S_OF_EmptyNamedCap(Observer, 'caption Blank0', 'Blank0', 0);
        S_OF_EmptyNamedCap(Observer, 'caption A cap', 'A cap', 0);
        S_OF_EmptyNamedCap(Observer, 'caption B cap', 'B cap', 0);
        S_OF_EmptyNamedCap(Observer, 'ordinal 0', '0', 0);
        S_OF_EmptyNamedCap(Observer, 'ordinal 1', '1', 0);
        S_OF_EmptyNamedCap(Observer, 'ordinal 2', '2', 0);
        S_OF_EmptyNamedCap(Observer, 'ordinal 3', '3', 0);
        S_OF_EmptyNamedCap(Observer, 'ordinal 99', '99', 0);
        S_OF_EmptyNamedCap(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption Blank0', 'ok|0|Blank0|0');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Blank0|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OF_EmptyNamedCap_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_EmptyNamedCap('', 9));
        Observer.Observe('space', U_OF_EmptyNamedCap(' ', 9));
        Observer.Observe('two spaces', U_OF_EmptyNamedCap('  ', 9));
        Observer.Observe('tab', U_OF_EmptyNamedCap(Tab(), 9));
        Observer.Observe('xyz', U_OF_EmptyNamedCap('xyz', 9));
        Observer.Observe('name A', U_OF_EmptyNamedCap('A', 9));
        Observer.Observe('name B', U_OF_EmptyNamedCap('B', 9));
        Observer.Observe('name lower A', U_OF_EmptyNamedCap('a', 9));
        Observer.Observe('caption Blank0', U_OF_EmptyNamedCap('Blank0', 9));
        Observer.Observe('caption A cap', U_OF_EmptyNamedCap('A cap', 9));
        Observer.Observe('caption B cap', U_OF_EmptyNamedCap('B cap', 9));
        Observer.Observe('ordinal 0', U_OF_EmptyNamedCap('0', 9));
        Observer.Observe('ordinal 1', U_OF_EmptyNamedCap('1', 9));
        Observer.Observe('ordinal 2', U_OF_EmptyNamedCap('2', 9));
        Observer.Observe('ordinal 3', U_OF_EmptyNamedCap('3', 9));
        Observer.Observe('ordinal 99', U_OF_EmptyNamedCap('99', 9));
        Observer.Observe('ordinal -1', U_OF_EmptyNamedCap('-1', 9));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption Blank0', 'ok|0|Blank0|0');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Blank0|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_EmptyNamedCap_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_EmptyNamedCap(Observer, 'empty', '', 9);
        S_OF_EmptyNamedCap(Observer, 'space', ' ', 9);
        S_OF_EmptyNamedCap(Observer, 'two spaces', '  ', 9);
        S_OF_EmptyNamedCap(Observer, 'tab', Tab(), 9);
        S_OF_EmptyNamedCap(Observer, 'xyz', 'xyz', 9);
        S_OF_EmptyNamedCap(Observer, 'name A', 'A', 9);
        S_OF_EmptyNamedCap(Observer, 'name B', 'B', 9);
        S_OF_EmptyNamedCap(Observer, 'name lower A', 'a', 9);
        S_OF_EmptyNamedCap(Observer, 'caption Blank0', 'Blank0', 9);
        S_OF_EmptyNamedCap(Observer, 'caption A cap', 'A cap', 9);
        S_OF_EmptyNamedCap(Observer, 'caption B cap', 'B cap', 9);
        S_OF_EmptyNamedCap(Observer, 'ordinal 0', '0', 9);
        S_OF_EmptyNamedCap(Observer, 'ordinal 1', '1', 9);
        S_OF_EmptyNamedCap(Observer, 'ordinal 2', '2', 9);
        S_OF_EmptyNamedCap(Observer, 'ordinal 3', '3', 9);
        S_OF_EmptyNamedCap(Observer, 'ordinal 99', '99', 9);
        S_OF_EmptyNamedCap(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|1|A cap|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower A', 'ok|1|A cap|1');
        Observer.Expect('caption Blank0', 'ok|0|Blank0|0');
        Observer.Expect('caption A cap', 'ok|1|A cap|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|Blank0|0');
        Observer.Expect('ordinal 1', 'ok|1|A cap|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: Blank0,A cap,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    local procedure Start_OF_SpaceEmptyCap()
    begin
        Clear(Row);
        Row.OSpaceEmptyCap := 2;
    end;

    local procedure U_OF_SpaceEmptyCap(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_SpaceEmptyCap();
        if Fmt = 9 then
            Ok := Evaluate(Row.OSpaceEmptyCap, Word, 9)
        else
            Ok := Evaluate(Row.OSpaceEmptyCap, Word);
        
        exit(Show(Ok, Row.OSpaceEmptyCap, Format(Row.OSpaceEmptyCap), Format(Row.OSpaceEmptyCap, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_SpaceEmptyCap(Word: Text; Fmt: Integer)
    begin
        Start_OF_SpaceEmptyCap();
        if Fmt = 9 then
            Evaluate(Row.OSpaceEmptyCap, Word, 9)
        else
            Evaluate(Row.OSpaceEmptyCap, Word);
    end;

    local procedure S_OF_SpaceEmptyCap(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_SpaceEmptyCap(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OSpaceEmptyCap, Format(Row.OSpaceEmptyCap), Format(Row.OSpaceEmptyCap, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OSpaceEmptyCap, Format(Row.OSpaceEmptyCap), Format(Row.OSpaceEmptyCap, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_SpaceEmptyCap_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_SpaceEmptyCap('', 0));
        Observer.Observe('space', U_OF_SpaceEmptyCap(' ', 0));
        Observer.Observe('two spaces', U_OF_SpaceEmptyCap('  ', 0));
        Observer.Observe('tab', U_OF_SpaceEmptyCap(Tab(), 0));
        Observer.Observe('xyz', U_OF_SpaceEmptyCap('xyz', 0));
        Observer.Observe('name A', U_OF_SpaceEmptyCap('A', 0));
        Observer.Observe('name B', U_OF_SpaceEmptyCap('B', 0));
        Observer.Observe('name lower A', U_OF_SpaceEmptyCap('a', 0));
        Observer.Observe('caption A cap', U_OF_SpaceEmptyCap('A cap', 0));
        Observer.Observe('caption B cap', U_OF_SpaceEmptyCap('B cap', 0));
        Observer.Observe('ordinal 0', U_OF_SpaceEmptyCap('0', 0));
        Observer.Observe('ordinal 1', U_OF_SpaceEmptyCap('1', 0));
        Observer.Observe('ordinal 2', U_OF_SpaceEmptyCap('2', 0));
        Observer.Observe('ordinal 3', U_OF_SpaceEmptyCap('3', 0));
        Observer.Observe('ordinal 99', U_OF_SpaceEmptyCap('99', 0));
        Observer.Observe('ordinal -1', U_OF_SpaceEmptyCap('-1', 0));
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
    procedure OEM_OF_SpaceEmptyCap_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_SpaceEmptyCap(Observer, 'empty', '', 0);
        S_OF_SpaceEmptyCap(Observer, 'space', ' ', 0);
        S_OF_SpaceEmptyCap(Observer, 'two spaces', '  ', 0);
        S_OF_SpaceEmptyCap(Observer, 'tab', Tab(), 0);
        S_OF_SpaceEmptyCap(Observer, 'xyz', 'xyz', 0);
        S_OF_SpaceEmptyCap(Observer, 'name A', 'A', 0);
        S_OF_SpaceEmptyCap(Observer, 'name B', 'B', 0);
        S_OF_SpaceEmptyCap(Observer, 'name lower A', 'a', 0);
        S_OF_SpaceEmptyCap(Observer, 'caption A cap', 'A cap', 0);
        S_OF_SpaceEmptyCap(Observer, 'caption B cap', 'B cap', 0);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 0', '0', 0);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 1', '1', 0);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 2', '2', 0);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 3', '3', 0);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 99', '99', 0);
        S_OF_SpaceEmptyCap(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_OF_SpaceEmptyCap_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_SpaceEmptyCap('', 9));
        Observer.Observe('space', U_OF_SpaceEmptyCap(' ', 9));
        Observer.Observe('two spaces', U_OF_SpaceEmptyCap('  ', 9));
        Observer.Observe('tab', U_OF_SpaceEmptyCap(Tab(), 9));
        Observer.Observe('xyz', U_OF_SpaceEmptyCap('xyz', 9));
        Observer.Observe('name A', U_OF_SpaceEmptyCap('A', 9));
        Observer.Observe('name B', U_OF_SpaceEmptyCap('B', 9));
        Observer.Observe('name lower A', U_OF_SpaceEmptyCap('a', 9));
        Observer.Observe('caption A cap', U_OF_SpaceEmptyCap('A cap', 9));
        Observer.Observe('caption B cap', U_OF_SpaceEmptyCap('B cap', 9));
        Observer.Observe('ordinal 0', U_OF_SpaceEmptyCap('0', 9));
        Observer.Observe('ordinal 1', U_OF_SpaceEmptyCap('1', 9));
        Observer.Observe('ordinal 2', U_OF_SpaceEmptyCap('2', 9));
        Observer.Observe('ordinal 3', U_OF_SpaceEmptyCap('3', 9));
        Observer.Observe('ordinal 99', U_OF_SpaceEmptyCap('99', 9));
        Observer.Observe('ordinal -1', U_OF_SpaceEmptyCap('-1', 9));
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
    procedure OEM_OF_SpaceEmptyCap_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_SpaceEmptyCap(Observer, 'empty', '', 9);
        S_OF_SpaceEmptyCap(Observer, 'space', ' ', 9);
        S_OF_SpaceEmptyCap(Observer, 'two spaces', '  ', 9);
        S_OF_SpaceEmptyCap(Observer, 'tab', Tab(), 9);
        S_OF_SpaceEmptyCap(Observer, 'xyz', 'xyz', 9);
        S_OF_SpaceEmptyCap(Observer, 'name A', 'A', 9);
        S_OF_SpaceEmptyCap(Observer, 'name B', 'B', 9);
        S_OF_SpaceEmptyCap(Observer, 'name lower A', 'a', 9);
        S_OF_SpaceEmptyCap(Observer, 'caption A cap', 'A cap', 9);
        S_OF_SpaceEmptyCap(Observer, 'caption B cap', 'B cap', 9);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 0', '0', 9);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 1', '1', 9);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 2', '2', 9);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 3', '3', 9);
        S_OF_SpaceEmptyCap(Observer, 'ordinal 99', '99', 9);
        S_OF_SpaceEmptyCap(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_OF_NamedEmptyCap()
    begin
        Clear(Row);
        Row.ONamedEmptyCap := 2;
    end;

    local procedure U_OF_NamedEmptyCap(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_NamedEmptyCap();
        if Fmt = 9 then
            Ok := Evaluate(Row.ONamedEmptyCap, Word, 9)
        else
            Ok := Evaluate(Row.ONamedEmptyCap, Word);
        
        exit(Show(Ok, Row.ONamedEmptyCap, Format(Row.ONamedEmptyCap), Format(Row.ONamedEmptyCap, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_NamedEmptyCap(Word: Text; Fmt: Integer)
    begin
        Start_OF_NamedEmptyCap();
        if Fmt = 9 then
            Evaluate(Row.ONamedEmptyCap, Word, 9)
        else
            Evaluate(Row.ONamedEmptyCap, Word);
    end;

    local procedure S_OF_NamedEmptyCap(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_NamedEmptyCap(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.ONamedEmptyCap, Format(Row.ONamedEmptyCap), Format(Row.ONamedEmptyCap, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.ONamedEmptyCap, Format(Row.ONamedEmptyCap), Format(Row.ONamedEmptyCap, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_NamedEmptyCap_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_NamedEmptyCap('', 0));
        Observer.Observe('space', U_OF_NamedEmptyCap(' ', 0));
        Observer.Observe('two spaces', U_OF_NamedEmptyCap('  ', 0));
        Observer.Observe('tab', U_OF_NamedEmptyCap(Tab(), 0));
        Observer.Observe('xyz', U_OF_NamedEmptyCap('xyz', 0));
        Observer.Observe('name None', U_OF_NamedEmptyCap('None', 0));
        Observer.Observe('name A', U_OF_NamedEmptyCap('A', 0));
        Observer.Observe('name B', U_OF_NamedEmptyCap('B', 0));
        Observer.Observe('name lower None', U_OF_NamedEmptyCap('none', 0));
        Observer.Observe('caption A cap', U_OF_NamedEmptyCap('A cap', 0));
        Observer.Observe('caption B cap', U_OF_NamedEmptyCap('B cap', 0));
        Observer.Observe('ordinal 0', U_OF_NamedEmptyCap('0', 0));
        Observer.Observe('ordinal 1', U_OF_NamedEmptyCap('1', 0));
        Observer.Observe('ordinal 2', U_OF_NamedEmptyCap('2', 0));
        Observer.Observe('ordinal 3', U_OF_NamedEmptyCap('3', 0));
        Observer.Observe('ordinal 99', U_OF_NamedEmptyCap('99', 0));
        Observer.Observe('ordinal -1', U_OF_NamedEmptyCap('-1', 0));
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
    procedure OEM_OF_NamedEmptyCap_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_NamedEmptyCap(Observer, 'empty', '', 0);
        S_OF_NamedEmptyCap(Observer, 'space', ' ', 0);
        S_OF_NamedEmptyCap(Observer, 'two spaces', '  ', 0);
        S_OF_NamedEmptyCap(Observer, 'tab', Tab(), 0);
        S_OF_NamedEmptyCap(Observer, 'xyz', 'xyz', 0);
        S_OF_NamedEmptyCap(Observer, 'name None', 'None', 0);
        S_OF_NamedEmptyCap(Observer, 'name A', 'A', 0);
        S_OF_NamedEmptyCap(Observer, 'name B', 'B', 0);
        S_OF_NamedEmptyCap(Observer, 'name lower None', 'none', 0);
        S_OF_NamedEmptyCap(Observer, 'caption A cap', 'A cap', 0);
        S_OF_NamedEmptyCap(Observer, 'caption B cap', 'B cap', 0);
        S_OF_NamedEmptyCap(Observer, 'ordinal 0', '0', 0);
        S_OF_NamedEmptyCap(Observer, 'ordinal 1', '1', 0);
        S_OF_NamedEmptyCap(Observer, 'ordinal 2', '2', 0);
        S_OF_NamedEmptyCap(Observer, 'ordinal 3', '3', 0);
        S_OF_NamedEmptyCap(Observer, 'ordinal 99', '99', 0);
        S_OF_NamedEmptyCap(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_OF_NamedEmptyCap_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_NamedEmptyCap('', 9));
        Observer.Observe('space', U_OF_NamedEmptyCap(' ', 9));
        Observer.Observe('two spaces', U_OF_NamedEmptyCap('  ', 9));
        Observer.Observe('tab', U_OF_NamedEmptyCap(Tab(), 9));
        Observer.Observe('xyz', U_OF_NamedEmptyCap('xyz', 9));
        Observer.Observe('name None', U_OF_NamedEmptyCap('None', 9));
        Observer.Observe('name A', U_OF_NamedEmptyCap('A', 9));
        Observer.Observe('name B', U_OF_NamedEmptyCap('B', 9));
        Observer.Observe('name lower None', U_OF_NamedEmptyCap('none', 9));
        Observer.Observe('caption A cap', U_OF_NamedEmptyCap('A cap', 9));
        Observer.Observe('caption B cap', U_OF_NamedEmptyCap('B cap', 9));
        Observer.Observe('ordinal 0', U_OF_NamedEmptyCap('0', 9));
        Observer.Observe('ordinal 1', U_OF_NamedEmptyCap('1', 9));
        Observer.Observe('ordinal 2', U_OF_NamedEmptyCap('2', 9));
        Observer.Observe('ordinal 3', U_OF_NamedEmptyCap('3', 9));
        Observer.Observe('ordinal 99', U_OF_NamedEmptyCap('99', 9));
        Observer.Observe('ordinal -1', U_OF_NamedEmptyCap('-1', 9));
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
    procedure OEM_OF_NamedEmptyCap_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_NamedEmptyCap(Observer, 'empty', '', 9);
        S_OF_NamedEmptyCap(Observer, 'space', ' ', 9);
        S_OF_NamedEmptyCap(Observer, 'two spaces', '  ', 9);
        S_OF_NamedEmptyCap(Observer, 'tab', Tab(), 9);
        S_OF_NamedEmptyCap(Observer, 'xyz', 'xyz', 9);
        S_OF_NamedEmptyCap(Observer, 'name None', 'None', 9);
        S_OF_NamedEmptyCap(Observer, 'name A', 'A', 9);
        S_OF_NamedEmptyCap(Observer, 'name B', 'B', 9);
        S_OF_NamedEmptyCap(Observer, 'name lower None', 'none', 9);
        S_OF_NamedEmptyCap(Observer, 'caption A cap', 'A cap', 9);
        S_OF_NamedEmptyCap(Observer, 'caption B cap', 'B cap', 9);
        S_OF_NamedEmptyCap(Observer, 'ordinal 0', '0', 9);
        S_OF_NamedEmptyCap(Observer, 'ordinal 1', '1', 9);
        S_OF_NamedEmptyCap(Observer, 'ordinal 2', '2', 9);
        S_OF_NamedEmptyCap(Observer, 'ordinal 3', '3', 9);
        S_OF_NamedEmptyCap(Observer, 'ordinal 99', '99', 9);
        S_OF_NamedEmptyCap(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_OF_NamedSpaceCapMid()
    begin
        Clear(Row);
        Row.ONamedSpaceCapMid := 2;
    end;

    local procedure U_OF_NamedSpaceCapMid(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_NamedSpaceCapMid();
        if Fmt = 9 then
            Ok := Evaluate(Row.ONamedSpaceCapMid, Word, 9)
        else
            Ok := Evaluate(Row.ONamedSpaceCapMid, Word);
        
        exit(Show(Ok, Row.ONamedSpaceCapMid, Format(Row.ONamedSpaceCapMid), Format(Row.ONamedSpaceCapMid, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_NamedSpaceCapMid(Word: Text; Fmt: Integer)
    begin
        Start_OF_NamedSpaceCapMid();
        if Fmt = 9 then
            Evaluate(Row.ONamedSpaceCapMid, Word, 9)
        else
            Evaluate(Row.ONamedSpaceCapMid, Word);
    end;

    local procedure S_OF_NamedSpaceCapMid(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_NamedSpaceCapMid(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.ONamedSpaceCapMid, Format(Row.ONamedSpaceCapMid), Format(Row.ONamedSpaceCapMid, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.ONamedSpaceCapMid, Format(Row.ONamedSpaceCapMid), Format(Row.ONamedSpaceCapMid, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_NamedSpaceCapMid_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_NamedSpaceCapMid('', 0));
        Observer.Observe('space', U_OF_NamedSpaceCapMid(' ', 0));
        Observer.Observe('two spaces', U_OF_NamedSpaceCapMid('  ', 0));
        Observer.Observe('tab', U_OF_NamedSpaceCapMid(Tab(), 0));
        Observer.Observe('xyz', U_OF_NamedSpaceCapMid('xyz', 0));
        Observer.Observe('name A', U_OF_NamedSpaceCapMid('A', 0));
        Observer.Observe('name None', U_OF_NamedSpaceCapMid('None', 0));
        Observer.Observe('name B', U_OF_NamedSpaceCapMid('B', 0));
        Observer.Observe('name lower A', U_OF_NamedSpaceCapMid('a', 0));
        Observer.Observe('caption A cap', U_OF_NamedSpaceCapMid('A cap', 0));
        Observer.Observe('caption B cap', U_OF_NamedSpaceCapMid('B cap', 0));
        Observer.Observe('ordinal 0', U_OF_NamedSpaceCapMid('0', 0));
        Observer.Observe('ordinal 1', U_OF_NamedSpaceCapMid('1', 0));
        Observer.Observe('ordinal 2', U_OF_NamedSpaceCapMid('2', 0));
        Observer.Observe('ordinal 3', U_OF_NamedSpaceCapMid('3', 0));
        Observer.Observe('ordinal 99', U_OF_NamedSpaceCapMid('99', 0));
        Observer.Observe('ordinal -1', U_OF_NamedSpaceCapMid('-1', 0));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|0|A cap|0');
        Observer.Expect('name None', 'ok|1| |1');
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
    procedure OEM_OF_NamedSpaceCapMid_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_NamedSpaceCapMid(Observer, 'empty', '', 0);
        S_OF_NamedSpaceCapMid(Observer, 'space', ' ', 0);
        S_OF_NamedSpaceCapMid(Observer, 'two spaces', '  ', 0);
        S_OF_NamedSpaceCapMid(Observer, 'tab', Tab(), 0);
        S_OF_NamedSpaceCapMid(Observer, 'xyz', 'xyz', 0);
        S_OF_NamedSpaceCapMid(Observer, 'name A', 'A', 0);
        S_OF_NamedSpaceCapMid(Observer, 'name None', 'None', 0);
        S_OF_NamedSpaceCapMid(Observer, 'name B', 'B', 0);
        S_OF_NamedSpaceCapMid(Observer, 'name lower A', 'a', 0);
        S_OF_NamedSpaceCapMid(Observer, 'caption A cap', 'A cap', 0);
        S_OF_NamedSpaceCapMid(Observer, 'caption B cap', 'B cap', 0);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 0', '0', 0);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 1', '1', 0);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 2', '2', 0);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 3', '3', 0);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 99', '99', 0);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: A cap, ,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|0|A cap|0');
        Observer.Expect('name None', 'ok|1| |1');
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
    procedure OEM_OF_NamedSpaceCapMid_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_NamedSpaceCapMid('', 9));
        Observer.Observe('space', U_OF_NamedSpaceCapMid(' ', 9));
        Observer.Observe('two spaces', U_OF_NamedSpaceCapMid('  ', 9));
        Observer.Observe('tab', U_OF_NamedSpaceCapMid(Tab(), 9));
        Observer.Observe('xyz', U_OF_NamedSpaceCapMid('xyz', 9));
        Observer.Observe('name A', U_OF_NamedSpaceCapMid('A', 9));
        Observer.Observe('name None', U_OF_NamedSpaceCapMid('None', 9));
        Observer.Observe('name B', U_OF_NamedSpaceCapMid('B', 9));
        Observer.Observe('name lower A', U_OF_NamedSpaceCapMid('a', 9));
        Observer.Observe('caption A cap', U_OF_NamedSpaceCapMid('A cap', 9));
        Observer.Observe('caption B cap', U_OF_NamedSpaceCapMid('B cap', 9));
        Observer.Observe('ordinal 0', U_OF_NamedSpaceCapMid('0', 9));
        Observer.Observe('ordinal 1', U_OF_NamedSpaceCapMid('1', 9));
        Observer.Observe('ordinal 2', U_OF_NamedSpaceCapMid('2', 9));
        Observer.Observe('ordinal 3', U_OF_NamedSpaceCapMid('3', 9));
        Observer.Observe('ordinal 99', U_OF_NamedSpaceCapMid('99', 9));
        Observer.Observe('ordinal -1', U_OF_NamedSpaceCapMid('-1', 9));
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|0|A cap|0');
        Observer.Expect('name None', 'ok|1| |1');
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
    procedure OEM_OF_NamedSpaceCapMid_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_NamedSpaceCapMid(Observer, 'empty', '', 9);
        S_OF_NamedSpaceCapMid(Observer, 'space', ' ', 9);
        S_OF_NamedSpaceCapMid(Observer, 'two spaces', '  ', 9);
        S_OF_NamedSpaceCapMid(Observer, 'tab', Tab(), 9);
        S_OF_NamedSpaceCapMid(Observer, 'xyz', 'xyz', 9);
        S_OF_NamedSpaceCapMid(Observer, 'name A', 'A', 9);
        S_OF_NamedSpaceCapMid(Observer, 'name None', 'None', 9);
        S_OF_NamedSpaceCapMid(Observer, 'name B', 'B', 9);
        S_OF_NamedSpaceCapMid(Observer, 'name lower A', 'a', 9);
        S_OF_NamedSpaceCapMid(Observer, 'caption A cap', 'A cap', 9);
        S_OF_NamedSpaceCapMid(Observer, 'caption B cap', 'B cap', 9);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 0', '0', 9);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 1', '1', 9);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 2', '2', 9);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 3', '3', 9);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal 99', '99', 9);
        S_OF_NamedSpaceCapMid(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty', 'ok|1| |1');
        Observer.Expect('space', 'ok|1| |1');
        Observer.Expect('two spaces', 'ok|1| |1');
        Observer.Expect('tab', 'ok|1| |1');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: A cap, ,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name A', 'ok|0|A cap|0');
        Observer.Expect('name None', 'ok|1| |1');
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




    local procedure Start_OF_EmptySpaceCapMid()
    begin
        Clear(Row);
        Row.OEmptySpaceCapMid := 2;
    end;

    local procedure U_OF_EmptySpaceCapMid(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_EmptySpaceCapMid();
        if Fmt = 9 then
            Ok := Evaluate(Row.OEmptySpaceCapMid, Word, 9)
        else
            Ok := Evaluate(Row.OEmptySpaceCapMid, Word);
        
        exit(Show(Ok, Row.OEmptySpaceCapMid, Format(Row.OEmptySpaceCapMid), Format(Row.OEmptySpaceCapMid, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_EmptySpaceCapMid(Word: Text; Fmt: Integer)
    begin
        Start_OF_EmptySpaceCapMid();
        if Fmt = 9 then
            Evaluate(Row.OEmptySpaceCapMid, Word, 9)
        else
            Evaluate(Row.OEmptySpaceCapMid, Word);
    end;

    local procedure S_OF_EmptySpaceCapMid(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_EmptySpaceCapMid(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OEmptySpaceCapMid, Format(Row.OEmptySpaceCapMid), Format(Row.OEmptySpaceCapMid, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OEmptySpaceCapMid, Format(Row.OEmptySpaceCapMid), Format(Row.OEmptySpaceCapMid, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_EmptySpaceCapMid_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_EmptySpaceCapMid('', 0));
        Observer.Observe('space', U_OF_EmptySpaceCapMid(' ', 0));
        Observer.Observe('two spaces', U_OF_EmptySpaceCapMid('  ', 0));
        Observer.Observe('tab', U_OF_EmptySpaceCapMid(Tab(), 0));
        Observer.Observe('xyz', U_OF_EmptySpaceCapMid('xyz', 0));
        Observer.Observe('name A', U_OF_EmptySpaceCapMid('A', 0));
        Observer.Observe('name B', U_OF_EmptySpaceCapMid('B', 0));
        Observer.Observe('name lower A', U_OF_EmptySpaceCapMid('a', 0));
        Observer.Observe('caption A cap', U_OF_EmptySpaceCapMid('A cap', 0));
        Observer.Observe('caption B cap', U_OF_EmptySpaceCapMid('B cap', 0));
        Observer.Observe('ordinal 0', U_OF_EmptySpaceCapMid('0', 0));
        Observer.Observe('ordinal 1', U_OF_EmptySpaceCapMid('1', 0));
        Observer.Observe('ordinal 2', U_OF_EmptySpaceCapMid('2', 0));
        Observer.Observe('ordinal 3', U_OF_EmptySpaceCapMid('3', 0));
        Observer.Observe('ordinal 99', U_OF_EmptySpaceCapMid('99', 0));
        Observer.Observe('ordinal -1', U_OF_EmptySpaceCapMid('-1', 0));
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
    procedure OEM_OF_EmptySpaceCapMid_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_EmptySpaceCapMid(Observer, 'empty', '', 0);
        S_OF_EmptySpaceCapMid(Observer, 'space', ' ', 0);
        S_OF_EmptySpaceCapMid(Observer, 'two spaces', '  ', 0);
        S_OF_EmptySpaceCapMid(Observer, 'tab', Tab(), 0);
        S_OF_EmptySpaceCapMid(Observer, 'xyz', 'xyz', 0);
        S_OF_EmptySpaceCapMid(Observer, 'name A', 'A', 0);
        S_OF_EmptySpaceCapMid(Observer, 'name B', 'B', 0);
        S_OF_EmptySpaceCapMid(Observer, 'name lower A', 'a', 0);
        S_OF_EmptySpaceCapMid(Observer, 'caption A cap', 'A cap', 0);
        S_OF_EmptySpaceCapMid(Observer, 'caption B cap', 'B cap', 0);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 0', '0', 0);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 1', '1', 0);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 2', '2', 0);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 3', '3', 0);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 99', '99', 0);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal -1', '-1', 0);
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
    procedure OEM_OF_EmptySpaceCapMid_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_EmptySpaceCapMid('', 9));
        Observer.Observe('space', U_OF_EmptySpaceCapMid(' ', 9));
        Observer.Observe('two spaces', U_OF_EmptySpaceCapMid('  ', 9));
        Observer.Observe('tab', U_OF_EmptySpaceCapMid(Tab(), 9));
        Observer.Observe('xyz', U_OF_EmptySpaceCapMid('xyz', 9));
        Observer.Observe('name A', U_OF_EmptySpaceCapMid('A', 9));
        Observer.Observe('name B', U_OF_EmptySpaceCapMid('B', 9));
        Observer.Observe('name lower A', U_OF_EmptySpaceCapMid('a', 9));
        Observer.Observe('caption A cap', U_OF_EmptySpaceCapMid('A cap', 9));
        Observer.Observe('caption B cap', U_OF_EmptySpaceCapMid('B cap', 9));
        Observer.Observe('ordinal 0', U_OF_EmptySpaceCapMid('0', 9));
        Observer.Observe('ordinal 1', U_OF_EmptySpaceCapMid('1', 9));
        Observer.Observe('ordinal 2', U_OF_EmptySpaceCapMid('2', 9));
        Observer.Observe('ordinal 3', U_OF_EmptySpaceCapMid('3', 9));
        Observer.Observe('ordinal 99', U_OF_EmptySpaceCapMid('99', 9));
        Observer.Observe('ordinal -1', U_OF_EmptySpaceCapMid('-1', 9));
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
    procedure OEM_OF_EmptySpaceCapMid_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_EmptySpaceCapMid(Observer, 'empty', '', 9);
        S_OF_EmptySpaceCapMid(Observer, 'space', ' ', 9);
        S_OF_EmptySpaceCapMid(Observer, 'two spaces', '  ', 9);
        S_OF_EmptySpaceCapMid(Observer, 'tab', Tab(), 9);
        S_OF_EmptySpaceCapMid(Observer, 'xyz', 'xyz', 9);
        S_OF_EmptySpaceCapMid(Observer, 'name A', 'A', 9);
        S_OF_EmptySpaceCapMid(Observer, 'name B', 'B', 9);
        S_OF_EmptySpaceCapMid(Observer, 'name lower A', 'a', 9);
        S_OF_EmptySpaceCapMid(Observer, 'caption A cap', 'A cap', 9);
        S_OF_EmptySpaceCapMid(Observer, 'caption B cap', 'B cap', 9);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 0', '0', 9);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 1', '1', 9);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 2', '2', 9);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 3', '3', 9);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal 99', '99', 9);
        S_OF_EmptySpaceCapMid(Observer, 'ordinal -1', '-1', 9);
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




    local procedure Start_OF_MixNoneEmpty()
    begin
        Clear(Row);
        Row.OMixNoneEmpty := 2;
    end;

    local procedure U_OF_MixNoneEmpty(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_MixNoneEmpty();
        if Fmt = 9 then
            Ok := Evaluate(Row.OMixNoneEmpty, Word, 9)
        else
            Ok := Evaluate(Row.OMixNoneEmpty, Word);
        
        exit(Show(Ok, Row.OMixNoneEmpty, Format(Row.OMixNoneEmpty), Format(Row.OMixNoneEmpty, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_MixNoneEmpty(Word: Text; Fmt: Integer)
    begin
        Start_OF_MixNoneEmpty();
        if Fmt = 9 then
            Evaluate(Row.OMixNoneEmpty, Word, 9)
        else
            Evaluate(Row.OMixNoneEmpty, Word);
    end;

    local procedure S_OF_MixNoneEmpty(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_MixNoneEmpty(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OMixNoneEmpty, Format(Row.OMixNoneEmpty), Format(Row.OMixNoneEmpty, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OMixNoneEmpty, Format(Row.OMixNoneEmpty), Format(Row.OMixNoneEmpty, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_MixNoneEmpty_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_MixNoneEmpty('', 0));
        Observer.Observe('space', U_OF_MixNoneEmpty(' ', 0));
        Observer.Observe('two spaces', U_OF_MixNoneEmpty('  ', 0));
        Observer.Observe('tab', U_OF_MixNoneEmpty(Tab(), 0));
        Observer.Observe('xyz', U_OF_MixNoneEmpty('xyz', 0));
        Observer.Observe('name None', U_OF_MixNoneEmpty('None', 0));
        Observer.Observe('name B', U_OF_MixNoneEmpty('B', 0));
        Observer.Observe('name lower None', U_OF_MixNoneEmpty('none', 0));
        Observer.Observe('caption Blank1', U_OF_MixNoneEmpty('Blank1', 0));
        Observer.Observe('caption B cap', U_OF_MixNoneEmpty('B cap', 0));
        Observer.Observe('ordinal 0', U_OF_MixNoneEmpty('0', 0));
        Observer.Observe('ordinal 1', U_OF_MixNoneEmpty('1', 0));
        Observer.Observe('ordinal 2', U_OF_MixNoneEmpty('2', 0));
        Observer.Observe('ordinal 3', U_OF_MixNoneEmpty('3', 0));
        Observer.Observe('ordinal 99', U_OF_MixNoneEmpty('99', 0));
        Observer.Observe('ordinal -1', U_OF_MixNoneEmpty('-1', 0));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|0|None|0');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|0|None|0');
        Observer.Expect('caption Blank1', 'ok|1|Blank1|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|None|0');
        Observer.Expect('ordinal 1', 'ok|1|Blank1|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_MixNoneEmpty_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_MixNoneEmpty(Observer, 'empty', '', 0);
        S_OF_MixNoneEmpty(Observer, 'space', ' ', 0);
        S_OF_MixNoneEmpty(Observer, 'two spaces', '  ', 0);
        S_OF_MixNoneEmpty(Observer, 'tab', Tab(), 0);
        S_OF_MixNoneEmpty(Observer, 'xyz', 'xyz', 0);
        S_OF_MixNoneEmpty(Observer, 'name None', 'None', 0);
        S_OF_MixNoneEmpty(Observer, 'name B', 'B', 0);
        S_OF_MixNoneEmpty(Observer, 'name lower None', 'none', 0);
        S_OF_MixNoneEmpty(Observer, 'caption Blank1', 'Blank1', 0);
        S_OF_MixNoneEmpty(Observer, 'caption B cap', 'B cap', 0);
        S_OF_MixNoneEmpty(Observer, 'ordinal 0', '0', 0);
        S_OF_MixNoneEmpty(Observer, 'ordinal 1', '1', 0);
        S_OF_MixNoneEmpty(Observer, 'ordinal 2', '2', 0);
        S_OF_MixNoneEmpty(Observer, 'ordinal 3', '3', 0);
        S_OF_MixNoneEmpty(Observer, 'ordinal 99', '99', 0);
        S_OF_MixNoneEmpty(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|0|None|0');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|0|None|0');
        Observer.Expect('caption Blank1', 'ok|1|Blank1|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|None|0');
        Observer.Expect('ordinal 1', 'ok|1|Blank1|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OF_MixNoneEmpty_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_MixNoneEmpty('', 9));
        Observer.Observe('space', U_OF_MixNoneEmpty(' ', 9));
        Observer.Observe('two spaces', U_OF_MixNoneEmpty('  ', 9));
        Observer.Observe('tab', U_OF_MixNoneEmpty(Tab(), 9));
        Observer.Observe('xyz', U_OF_MixNoneEmpty('xyz', 9));
        Observer.Observe('name None', U_OF_MixNoneEmpty('None', 9));
        Observer.Observe('name B', U_OF_MixNoneEmpty('B', 9));
        Observer.Observe('name lower None', U_OF_MixNoneEmpty('none', 9));
        Observer.Observe('caption Blank1', U_OF_MixNoneEmpty('Blank1', 9));
        Observer.Observe('caption B cap', U_OF_MixNoneEmpty('B cap', 9));
        Observer.Observe('ordinal 0', U_OF_MixNoneEmpty('0', 9));
        Observer.Observe('ordinal 1', U_OF_MixNoneEmpty('1', 9));
        Observer.Observe('ordinal 2', U_OF_MixNoneEmpty('2', 9));
        Observer.Observe('ordinal 3', U_OF_MixNoneEmpty('3', 9));
        Observer.Observe('ordinal 99', U_OF_MixNoneEmpty('99', 9));
        Observer.Observe('ordinal -1', U_OF_MixNoneEmpty('-1', 9));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|0|None|0');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|0|None|0');
        Observer.Expect('caption Blank1', 'ok|1|Blank1|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|None|0');
        Observer.Expect('ordinal 1', 'ok|1|Blank1|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_MixNoneEmpty_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_MixNoneEmpty(Observer, 'empty', '', 9);
        S_OF_MixNoneEmpty(Observer, 'space', ' ', 9);
        S_OF_MixNoneEmpty(Observer, 'two spaces', '  ', 9);
        S_OF_MixNoneEmpty(Observer, 'tab', Tab(), 9);
        S_OF_MixNoneEmpty(Observer, 'xyz', 'xyz', 9);
        S_OF_MixNoneEmpty(Observer, 'name None', 'None', 9);
        S_OF_MixNoneEmpty(Observer, 'name B', 'B', 9);
        S_OF_MixNoneEmpty(Observer, 'name lower None', 'none', 9);
        S_OF_MixNoneEmpty(Observer, 'caption Blank1', 'Blank1', 9);
        S_OF_MixNoneEmpty(Observer, 'caption B cap', 'B cap', 9);
        S_OF_MixNoneEmpty(Observer, 'ordinal 0', '0', 9);
        S_OF_MixNoneEmpty(Observer, 'ordinal 1', '1', 9);
        S_OF_MixNoneEmpty(Observer, 'ordinal 2', '2', 9);
        S_OF_MixNoneEmpty(Observer, 'ordinal 3', '3', 9);
        S_OF_MixNoneEmpty(Observer, 'ordinal 99', '99', 9);
        S_OF_MixNoneEmpty(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|0|None|0');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|0|None|0');
        Observer.Expect('caption Blank1', 'ok|1|Blank1|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|None|0');
        Observer.Expect('ordinal 1', 'ok|1|Blank1|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: None,Blank1,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    local procedure Start_OF_MixEmptyNone()
    begin
        Clear(Row);
        Row.OMixEmptyNone := 2;
    end;

    local procedure U_OF_MixEmptyNone(Word: Text; Fmt: Integer): Text
    var
        Ok: Boolean;
    begin
        Start_OF_MixEmptyNone();
        if Fmt = 9 then
            Ok := Evaluate(Row.OMixEmptyNone, Word, 9)
        else
            Ok := Evaluate(Row.OMixEmptyNone, Word);
        
        exit(Show(Ok, Row.OMixEmptyNone, Format(Row.OMixEmptyNone), Format(Row.OMixEmptyNone, 0, 9)));
    end;

    [TryFunction]
    local procedure T_OF_MixEmptyNone(Word: Text; Fmt: Integer)
    begin
        Start_OF_MixEmptyNone();
        if Fmt = 9 then
            Evaluate(Row.OMixEmptyNone, Word, 9)
        else
            Evaluate(Row.OMixEmptyNone, Word);
    end;

    local procedure S_OF_MixEmptyNone(var Observer: Codeunit "Probe Observer"; Name: Text; Word: Text; Fmt: Integer)
    begin
        ClearLastError();
        if T_OF_MixEmptyNone(Word, Fmt) then begin
            
            Observer.Observe(Name, Show(true, Row.OMixEmptyNone, Format(Row.OMixEmptyNone), Format(Row.OMixEmptyNone, 0, 9)));
        end else begin
            Observer.ObserveError(Name);
            
            Observer.Observe(Name + '|after', Show(false, Row.OMixEmptyNone, Format(Row.OMixEmptyNone), Format(Row.OMixEmptyNone, 0, 9)));
        end;
    end;

    [Test]
    procedure OEM_OF_MixEmptyNone_Fmt0_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_MixEmptyNone('', 0));
        Observer.Observe('space', U_OF_MixEmptyNone(' ', 0));
        Observer.Observe('two spaces', U_OF_MixEmptyNone('  ', 0));
        Observer.Observe('tab', U_OF_MixEmptyNone(Tab(), 0));
        Observer.Observe('xyz', U_OF_MixEmptyNone('xyz', 0));
        Observer.Observe('name None', U_OF_MixEmptyNone('None', 0));
        Observer.Observe('name B', U_OF_MixEmptyNone('B', 0));
        Observer.Observe('name lower None', U_OF_MixEmptyNone('none', 0));
        Observer.Observe('caption B cap', U_OF_MixEmptyNone('B cap', 0));
        Observer.Observe('ordinal 0', U_OF_MixEmptyNone('0', 0));
        Observer.Observe('ordinal 1', U_OF_MixEmptyNone('1', 0));
        Observer.Observe('ordinal 2', U_OF_MixEmptyNone('2', 0));
        Observer.Observe('ordinal 3', U_OF_MixEmptyNone('3', 0));
        Observer.Observe('ordinal 99', U_OF_MixEmptyNone('99', 0));
        Observer.Observe('ordinal -1', U_OF_MixEmptyNone('-1', 0));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|1|None|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|1|None|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|None|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_MixEmptyNone_Fmt0_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_MixEmptyNone(Observer, 'empty', '', 0);
        S_OF_MixEmptyNone(Observer, 'space', ' ', 0);
        S_OF_MixEmptyNone(Observer, 'two spaces', '  ', 0);
        S_OF_MixEmptyNone(Observer, 'tab', Tab(), 0);
        S_OF_MixEmptyNone(Observer, 'xyz', 'xyz', 0);
        S_OF_MixEmptyNone(Observer, 'name None', 'None', 0);
        S_OF_MixEmptyNone(Observer, 'name B', 'B', 0);
        S_OF_MixEmptyNone(Observer, 'name lower None', 'none', 0);
        S_OF_MixEmptyNone(Observer, 'caption B cap', 'B cap', 0);
        S_OF_MixEmptyNone(Observer, 'ordinal 0', '0', 0);
        S_OF_MixEmptyNone(Observer, 'ordinal 1', '1', 0);
        S_OF_MixEmptyNone(Observer, 'ordinal 2', '2', 0);
        S_OF_MixEmptyNone(Observer, 'ordinal 3', '3', 0);
        S_OF_MixEmptyNone(Observer, 'ordinal 99', '99', 0);
        S_OF_MixEmptyNone(Observer, 'ordinal -1', '-1', 0);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|1|None|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|1|None|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|None|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;




    [Test]
    procedure OEM_OF_MixEmptyNone_Fmt9_Used()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', U_OF_MixEmptyNone('', 9));
        Observer.Observe('space', U_OF_MixEmptyNone(' ', 9));
        Observer.Observe('two spaces', U_OF_MixEmptyNone('  ', 9));
        Observer.Observe('tab', U_OF_MixEmptyNone(Tab(), 9));
        Observer.Observe('xyz', U_OF_MixEmptyNone('xyz', 9));
        Observer.Observe('name None', U_OF_MixEmptyNone('None', 9));
        Observer.Observe('name B', U_OF_MixEmptyNone('B', 9));
        Observer.Observe('name lower None', U_OF_MixEmptyNone('none', 9));
        Observer.Observe('caption B cap', U_OF_MixEmptyNone('B cap', 9));
        Observer.Observe('ordinal 0', U_OF_MixEmptyNone('0', 9));
        Observer.Observe('ordinal 1', U_OF_MixEmptyNone('1', 9));
        Observer.Observe('ordinal 2', U_OF_MixEmptyNone('2', 9));
        Observer.Observe('ordinal 3', U_OF_MixEmptyNone('3', 9));
        Observer.Observe('ordinal 99', U_OF_MixEmptyNone('99', 9));
        Observer.Observe('ordinal -1', U_OF_MixEmptyNone('-1', 9));
        Observer.Expect('empty', 'rejected|2|B cap|2');
        Observer.Expect('space', 'rejected|2|B cap|2');
        Observer.Expect('two spaces', 'rejected|2|B cap|2');
        Observer.Expect('tab', 'rejected|2|B cap|2');
        Observer.Expect('xyz', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|1|None|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|1|None|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|None|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1', 'rejected|2|B cap|2');
        Observer.Verify();
    end;


    [Test]
    procedure OEM_OF_MixEmptyNone_Fmt9_Stmt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        S_OF_MixEmptyNone(Observer, 'empty', '', 9);
        S_OF_MixEmptyNone(Observer, 'space', ' ', 9);
        S_OF_MixEmptyNone(Observer, 'two spaces', '  ', 9);
        S_OF_MixEmptyNone(Observer, 'tab', Tab(), 9);
        S_OF_MixEmptyNone(Observer, 'xyz', 'xyz', 9);
        S_OF_MixEmptyNone(Observer, 'name None', 'None', 9);
        S_OF_MixEmptyNone(Observer, 'name B', 'B', 9);
        S_OF_MixEmptyNone(Observer, 'name lower None', 'none', 9);
        S_OF_MixEmptyNone(Observer, 'caption B cap', 'B cap', 9);
        S_OF_MixEmptyNone(Observer, 'ordinal 0', '0', 9);
        S_OF_MixEmptyNone(Observer, 'ordinal 1', '1', 9);
        S_OF_MixEmptyNone(Observer, 'ordinal 2', '2', 9);
        S_OF_MixEmptyNone(Observer, 'ordinal 3', '3', 9);
        S_OF_MixEmptyNone(Observer, 'ordinal 99', '99', 9);
        S_OF_MixEmptyNone(Observer, 'ordinal -1', '-1', 9);
        Observer.Expect('empty|text', ''''' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('empty|code', 'InvalidOptionString');
        Observer.Expect('empty|after', 'rejected|2|B cap|2');
        Observer.Expect('space|text', ''' '' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('space|code', 'InvalidOptionString');
        Observer.Expect('space|after', 'rejected|2|B cap|2');
        Observer.Expect('two spaces|text', '''  '' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('two spaces|code', 'InvalidOptionString');
        Observer.Expect('two spaces|after', 'rejected|2|B cap|2');
        Observer.Expect('tab|text', '''\t'' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('tab|code', 'InvalidOptionString');
        Observer.Expect('tab|after', 'rejected|2|B cap|2');
        Observer.Expect('xyz|text', '''xyz'' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('xyz|code', 'InvalidOptionString');
        Observer.Expect('xyz|after', 'rejected|2|B cap|2');
        Observer.Expect('name None', 'ok|1|None|1');
        Observer.Expect('name B', 'ok|2|B cap|2');
        Observer.Expect('name lower None', 'ok|1|None|1');
        Observer.Expect('caption B cap', 'ok|2|B cap|2');
        Observer.Expect('ordinal 0', 'ok|0|0|0');
        Observer.Expect('ordinal 1', 'ok|1|None|1');
        Observer.Expect('ordinal 2', 'ok|2|B cap|2');
        Observer.Expect('ordinal 3', 'ok|3|3|3');
        Observer.Expect('ordinal 99', 'ok|99|99|99');
        Observer.Expect('ordinal -1|text', '''-1'' is not an option. The existing options are: ,None,B cap');
        Observer.Expect('ordinal -1|code', 'InvalidOptionString');
        Observer.Expect('ordinal -1|after', 'rejected|2|B cap|2');
        Observer.Verify();
    end;



}
