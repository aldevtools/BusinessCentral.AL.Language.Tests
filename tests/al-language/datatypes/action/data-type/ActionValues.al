// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/action/action-option
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (codeunit 69160)
// BC versions: 27, 28, 29
// Area: a value of type Action, apart from the pages that return one.
//   - the number of every member, read through a Variant or a field (AL cannot convert an Action itself: AL0122);
//   - Evaluate into an Action: names, beginnings of names, numbers, white space, rejected texts, format numbers, targets;
//   - the members AL cannot name (CloseOK, FormHelp, Print, Preview, Import .. ExcelDataset), which only Evaluate and a request page give;
//   - a Variant into an Action; an Option declared with the same member names is no Action;
//   - Format: lengths, standard format numbers and format strings.
// Not here: comparisons other than = and <>, arithmetic and assignments between Action and another type do not compile (AL0175, AL0122).
// Left out: the format string '<Standard Format,-1>' raises an overflow error of the platform.

codeunit 89976 "DTY Action Values Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalAction: Action;

    [Test]
    procedure Members_VariantToInteger_IsTheirNumber()
    var
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Initialize();
        Observer.Observe('None', Shown(Action::None));
        Observer.Observe('OK', Shown(Action::OK));
        Observer.Observe('Cancel', Shown(Action::Cancel));
        Observer.Observe('LookupOK', Shown(Action::LookupOK));
        Observer.Observe('LookupCancel', Shown(Action::LookupCancel));
        Observer.Observe('Yes', Shown(Action::Yes));
        Observer.Observe('No', Shown(Action::No));
        Observer.Observe('RunObject', Shown(Action::RunObject));
        Observer.Observe('RunSystem', Shown(Action::RunSystem));
        Observer.Observe('never assigned', Shown(A));
        Observer.Expect('None', 'None=0');
        Observer.Expect('OK', 'OK=1');
        Observer.Expect('Cancel', 'Cancel=2');
        Observer.Expect('LookupOK', 'LookupOK=3');
        Observer.Expect('LookupCancel', 'LookupCancel=4');
        Observer.Expect('Yes', 'Yes=5');
        Observer.Expect('No', 'No=6');
        Observer.Expect('RunObject', 'RunObject=9');
        Observer.Expect('RunSystem', 'RunSystem=10');
        Observer.Expect('never assigned', 'None=0');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_NamesAlCannotName_GiveTheMember()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Read(Observer, 'CloseOK');
        Read(Observer, 'FormHelp');
        Read(Observer, 'Print');
        Read(Observer, 'Preview');
        Read(Observer, 'Import');
        Read(Observer, 'Export');
        Read(Observer, 'Pdf');
        Read(Observer, 'Word');
        Read(Observer, 'Excel');
        Read(Observer, 'Xml');
        Read(Observer, 'Parameters');
        Read(Observer, 'Schedule');
        Read(Observer, 'PreviewPrint');
        Read(Observer, 'ExcelDataset');
        Observer.Expect('[CloseOK]', 'Yes/CloseOK=7');
        Observer.Expect('[FormHelp]', 'Yes/FormHelp=8');
        Observer.Expect('[Print]', 'Yes/Print=11');
        Observer.Expect('[Preview]', 'Yes/Preview=12');
        Observer.Expect('[Import]', 'Yes/Import=13');
        Observer.Expect('[Export]', 'Yes/Export=14');
        Observer.Expect('[Pdf]', 'Yes/Pdf=15');
        Observer.Expect('[Word]', 'Yes/Word=16');
        Observer.Expect('[Excel]', 'Yes/Excel=17');
        Observer.Expect('[Xml]', 'Yes/Xml=18');
        Observer.Expect('[Parameters]', 'Yes/Parameters=19');
        Observer.Expect('[Schedule]', 'Yes/Schedule=20');
        Observer.Expect('[PreviewPrint]', 'Yes/PreviewPrint=21');
        Observer.Expect('[ExcelDataset]', 'Yes/ExcelDataset=22');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Numbers_GiveTheMember()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Read(Observer, '0');
        Read(Observer, '1');
        Read(Observer, '2');
        Read(Observer, '3');
        Read(Observer, '4');
        Read(Observer, '5');
        Read(Observer, '6');
        Read(Observer, '7');
        Read(Observer, '8');
        Read(Observer, '9');
        Read(Observer, '10');
        Read(Observer, '11');
        Read(Observer, '12');
        Read(Observer, '13');
        Read(Observer, '14');
        Read(Observer, '15');
        Read(Observer, '16');
        Read(Observer, '17');
        Read(Observer, '18');
        Read(Observer, '19');
        Read(Observer, '20');
        Read(Observer, '21');
        Read(Observer, '22');
        Read(Observer, '23');
        Read(Observer, '24');
        Observer.Expect('[0]', 'Yes/None=0');
        Observer.Expect('[1]', 'Yes/OK=1');
        Observer.Expect('[2]', 'Yes/Cancel=2');
        Observer.Expect('[3]', 'Yes/LookupOK=3');
        Observer.Expect('[4]', 'Yes/LookupCancel=4');
        Observer.Expect('[5]', 'Yes/Yes=5');
        Observer.Expect('[6]', 'Yes/No=6');
        Observer.Expect('[7]', 'Yes/CloseOK=7');
        Observer.Expect('[8]', 'Yes/FormHelp=8');
        Observer.Expect('[9]', 'Yes/RunObject=9');
        Observer.Expect('[10]', 'Yes/RunSystem=10');
        Observer.Expect('[11]', 'Yes/Print=11');
        Observer.Expect('[12]', 'Yes/Preview=12');
        Observer.Expect('[13]', 'Yes/Import=13');
        Observer.Expect('[14]', 'Yes/Export=14');
        Observer.Expect('[15]', 'Yes/Pdf=15');
        Observer.Expect('[16]', 'Yes/Word=16');
        Observer.Expect('[17]', 'Yes/Excel=17');
        Observer.Expect('[18]', 'Yes/Xml=18');
        Observer.Expect('[19]', 'Yes/Parameters=19');
        Observer.Expect('[20]', 'Yes/Schedule=20');
        Observer.Expect('[21]', 'Yes/PreviewPrint=21');
        Observer.Expect('[22]', 'Yes/ExcelDataset=22');
        Observer.Expect('[23]', 'No/Yes=5');
        Observer.Expect('[24]', 'No/Yes=5');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_OtherCase_GivesTheMember()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Read(Observer, 'print');
        Read(Observer, 'PREVIEW');
        Read(Observer, 'pRiNt');
        Read(Observer, 'runobject');
        Read(Observer, 'RUNSYSTEM');
        Read(Observer, 'closeok');
        Read(Observer, 'lookupcancel');
        Observer.Expect('[print]', 'Yes/Print=11');
        Observer.Expect('[PREVIEW]', 'Yes/Preview=12');
        Observer.Expect('[pRiNt]', 'Yes/Print=11');
        Observer.Expect('[runobject]', 'Yes/RunObject=9');
        Observer.Expect('[RUNSYSTEM]', 'Yes/RunSystem=10');
        Observer.Expect('[closeok]', 'Yes/CloseOK=7');
        Observer.Expect('[lookupcancel]', 'Yes/LookupCancel=4');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_BeginningOfAName_GivesTheFirstMember()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Read(Observer, 'N');
        Read(Observer, 'O');
        Read(Observer, 'C');
        Read(Observer, 'Ca');
        Read(Observer, 'Cl');
        Read(Observer, 'L');
        Read(Observer, 'LookupC');
        Read(Observer, 'Y');
        Read(Observer, 'F');
        Read(Observer, 'R');
        Read(Observer, 'RunS');
        Read(Observer, 'P');
        Read(Observer, 'Pr');
        Read(Observer, 'Pre');
        Read(Observer, 'PreviewP');
        Read(Observer, 'Pd');
        Read(Observer, 'Par');
        Read(Observer, 'I');
        Read(Observer, 'E');
        Read(Observer, 'Exc');
        Read(Observer, 'ExcelD');
        Read(Observer, 'W');
        Read(Observer, 'X');
        Read(Observer, 'S');
        Observer.Expect('[N]', 'Yes/None=0');
        Observer.Expect('[O]', 'Yes/OK=1');
        Observer.Expect('[C]', 'Yes/Cancel=2');
        Observer.Expect('[Ca]', 'Yes/Cancel=2');
        Observer.Expect('[Cl]', 'Yes/CloseOK=7');
        Observer.Expect('[L]', 'Yes/LookupOK=3');
        Observer.Expect('[LookupC]', 'Yes/LookupCancel=4');
        Observer.Expect('[Y]', 'Yes/Yes=5');
        Observer.Expect('[F]', 'Yes/FormHelp=8');
        Observer.Expect('[R]', 'Yes/RunObject=9');
        Observer.Expect('[RunS]', 'Yes/RunSystem=10');
        Observer.Expect('[P]', 'Yes/Print=11');
        Observer.Expect('[Pr]', 'Yes/Print=11');
        Observer.Expect('[Pre]', 'Yes/Preview=12');
        Observer.Expect('[PreviewP]', 'Yes/PreviewPrint=21');
        Observer.Expect('[Pd]', 'Yes/Pdf=15');
        Observer.Expect('[Par]', 'Yes/Parameters=19');
        Observer.Expect('[I]', 'Yes/Import=13');
        Observer.Expect('[E]', 'Yes/Export=14');
        Observer.Expect('[Exc]', 'Yes/Excel=17');
        Observer.Expect('[ExcelD]', 'Yes/ExcelDataset=22');
        Observer.Expect('[W]', 'Yes/Word=16');
        Observer.Expect('[X]', 'Yes/Xml=18');
        Observer.Expect('[S]', 'Yes/Schedule=20');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_OtherTexts_AreRejectedAndKeepTheValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Read(Observer, 'Help');
        Read(Observer, 'Printx');
        Read(Observer, 'Print Preview');
        Read(Observer, 'Print,Preview');
        Read(Observer, 'PrintPreview');
        Read(Observer, 'Lookup OK');
        Read(Observer, 'CloseCancel');
        Read(Observer, 'O K');
        Read(Observer, 'Ok.');
        Read(Observer, '|');
        Read(Observer, '?');
        Read(Observer, 'True');
        Read(Observer, 'Drucken');
        Read(Observer, '-1');
        Read(Observer, '-11');
        Read(Observer, '99');
        Read(Observer, '2147483647');
        Read(Observer, '2147483648');
        Read(Observer, '4294967297');
        Read(Observer, '1.0');
        Read(Observer, '1,0');
        Read(Observer, '11 x');
        Observer.Expect('[Help]', 'No/Yes=5');
        Observer.Expect('[Printx]', 'No/Yes=5');
        Observer.Expect('[Print Preview]', 'No/Yes=5');
        Observer.Expect('[Print,Preview]', 'No/Yes=5');
        Observer.Expect('[PrintPreview]', 'No/Yes=5');
        Observer.Expect('[Lookup OK]', 'No/Yes=5');
        Observer.Expect('[CloseCancel]', 'No/Yes=5');
        Observer.Expect('[O K]', 'No/Yes=5');
        Observer.Expect('[Ok.]', 'No/Yes=5');
        Observer.Expect('[|]', 'No/Yes=5');
        Observer.Expect('[?]', 'No/Yes=5');
        Observer.Expect('[True]', 'No/Yes=5');
        Observer.Expect('[Drucken]', 'No/Yes=5');
        Observer.Expect('[-1]', 'No/Yes=5');
        Observer.Expect('[-11]', 'No/Yes=5');
        Observer.Expect('[99]', 'No/Yes=5');
        Observer.Expect('[2147483647]', 'No/Yes=5');
        Observer.Expect('[2147483648]', 'No/Yes=5');
        Observer.Expect('[4294967297]', 'No/Yes=5');
        Observer.Expect('[1.0]', 'No/Yes=5');
        Observer.Expect('[1,0]', 'No/Yes=5');
        Observer.Expect('[11 x]', 'No/Yes=5');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_NumberForms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Read(Observer, '+7');
        Read(Observer, '+11');
        Read(Observer, '+0');
        Read(Observer, '-0');
        Read(Observer, '-00');
        Read(Observer, '00');
        Read(Observer, '007');
        Read(Observer, '0011');
        Read(Observer, '0000000000000012');
        Read(Observer, ' 11 ');
        Read(Observer, '+-1');
        Read(Observer, '-+1');
        Read(Observer, '--0');
        Read(Observer, '- 0');
        Read(Observer, '+ 1');
        Read(Observer, '1 1');
        Read(Observer, '+');
        Read(Observer, '-');
        Read(Observer, '(1)');
        Read(Observer, '1-');
        Read(Observer, '0x1');
        Read(Observer, '1e1');
        Read(Observer, '1.');
        Observer.Expect('[+7]', 'Yes/CloseOK=7');
        Observer.Expect('[+11]', 'Yes/Print=11');
        Observer.Expect('[+0]', 'Yes/None=0');
        Observer.Expect('[-0]', 'Yes/None=0');
        Observer.Expect('[-00]', 'Yes/None=0');
        Observer.Expect('[00]', 'Yes/None=0');
        Observer.Expect('[007]', 'Yes/CloseOK=7');
        Observer.Expect('[0011]', 'Yes/Print=11');
        Observer.Expect('[0000000000000012]', 'Yes/Preview=12');
        Observer.Expect('[ 11 ]', 'Yes/Print=11');
        Observer.Expect('[+-1]', 'No/Yes=5');
        Observer.Expect('[-+1]', 'No/Yes=5');
        Observer.Expect('[--0]', 'No/Yes=5');
        Observer.Expect('[- 0]', 'No/Yes=5');
        Observer.Expect('[+ 1]', 'No/Yes=5');
        Observer.Expect('[1 1]', 'No/Yes=5');
        Observer.Expect('[+]', 'No/Yes=5');
        Observer.Expect('[-]', 'No/Yes=5');
        Observer.Expect('[(1)]', 'No/Yes=5');
        Observer.Expect('[1-]', 'No/Yes=5');
        Observer.Expect('[0x1]', 'No/Yes=5');
        Observer.Expect('[1e1]', 'No/Yes=5');
        Observer.Expect('[1.]', 'No/Yes=5');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_BlankText_GivesNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Read(Observer, '');
        Read(Observer, ' ');
        Read(Observer, '   ');
        Observer.Expect('[]', 'Yes/None=0');
        Observer.Expect('[ ]', 'Yes/None=0');
        Observer.Expect('[   ]', 'Yes/None=0');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_WhiteSpaceAroundTheText_IsIgnored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Around(Observer, 'tab', 9);
        Around(Observer, 'line feed', 10);
        Around(Observer, 'vertical tab', 11);
        Around(Observer, 'form feed', 12);
        Around(Observer, 'carriage return', 13);
        Around(Observer, 'blank', 32);
        Around(Observer, 'next line', 133);
        Around(Observer, 'no-break space', 160);
        Around(Observer, 'ogham space', 5760);
        Around(Observer, 'en quad', 8192);
        Around(Observer, 'em space', 8195);
        Around(Observer, 'line separator', 8232);
        Around(Observer, 'ideographic space', 12288);
        Observer.Expect('tab', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('line feed', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('vertical tab', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('form feed', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('carriage return', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('blank', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('next line', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('no-break space', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('ogham space', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('en quad', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('em space', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('line separator', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Expect('ideographic space', 'before Yes/Print, after Yes/OK, alone Yes/None');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_OtherInvisibleCharacters_AreRejected()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Around(Observer, 'file separator', 28);
        Around(Observer, 'unit separator', 31);
        Around(Observer, 'zero width space', 8203);
        Around(Observer, 'byte order mark', 65279);
        Observer.Expect('file separator', 'before No/Yes, after No/Yes, alone No/Yes');
        Observer.Expect('unit separator', 'before No/Yes, after No/Yes, alone No/Yes');
        Observer.Expect('zero width space', 'before No/Yes, after No/Yes, alone No/Yes');
        Observer.Expect('byte order mark', 'before No/Yes, after No/Yes, alone No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Statement_RejectedText_Raises()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadStatement(Observer, 'bogus');
        ReadStatement(Observer, '  bogus ');
        ReadStatement(Observer, '23');
        Observer.Expect('[bogus]|text', '''bogus'' is not an option. The existing options are: None, OK, Cancel, LookupOK, LookupCancel, Yes, No, CloseOK, FormHelp, RunObject, RunSystem, Print, Preview, Import, Export, Pdf, Word, Excel, Xml, Parameters, Schedule, PreviewPrint, ExcelDataset');
        Observer.Expect('[bogus]|code', 'InvalidOptionString');
        Observer.Expect('[bogus] value', 'Yes=5');
        Observer.Expect('[  bogus ]|text', '''bogus'' is not an option. The existing options are: None, OK, Cancel, LookupOK, LookupCancel, Yes, No, CloseOK, FormHelp, RunObject, RunSystem, Print, Preview, Import, Export, Pdf, Word, Excel, Xml, Parameters, Schedule, PreviewPrint, ExcelDataset');
        Observer.Expect('[  bogus ]|code', 'InvalidOptionString');
        Observer.Expect('[  bogus ] value', 'Yes=5');
        Observer.Expect('[23]|text', '''23'' is not an option. The existing options are: None, OK, Cancel, LookupOK, LookupCancel, Yes, No, CloseOK, FormHelp, RunObject, RunSystem, Print, Preview, Import, Export, Pdf, Word, Excel, Xml, Parameters, Schedule, PreviewPrint, ExcelDataset');
        Observer.Expect('[23]|code', 'InvalidOptionString');
        Observer.Expect('[23] value', 'Yes=5');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Statement_ServedTexts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadStatement(Observer, 'Print');
        ReadStatement(Observer, '12');
        ReadStatement(Observer, '');
        ReadStatement(Observer, '7');
        ReadStatement(Observer, '-0');
        Observer.Expect('[Print]|text', 'read Print=11');
        Observer.Expect('[Print]|code', 'Dialog');
        Observer.Expect('[Print] value', 'Print=11');
        Observer.Expect('[12]|text', 'read Preview=12');
        Observer.Expect('[12]|code', 'Dialog');
        Observer.Expect('[12] value', 'Preview=12');
        Observer.Expect('[]|text', 'read None=0');
        Observer.Expect('[]|code', 'Dialog');
        Observer.Expect('[] value', 'None=0');
        Observer.Expect('[7]|text', 'read CloseOK=7');
        Observer.Expect('[7]|code', 'Dialog');
        Observer.Expect('[7] value', 'CloseOK=7');
        Observer.Expect('[-0]|text', 'read None=0');
        Observer.Expect('[-0]|code', 'Dialog');
        Observer.Expect('[-0] value', 'None=0');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Statement_WhiteSpaceInside_StaysInTheError()
    var
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Initialize();
        asserterror Evaluate(A, Character(160) + 'a' + Character(9) + 'b' + Character(160) + 'c' + Character(10));
        Observer.Observe('inside', CopyStr(GetLastErrorText(), 1, 60));
        Observer.Observe('holds a TAB', Format(StrPos(GetLastErrorText(), Character(9))));
        asserterror Evaluate(A, 'a' + Character(10) + 'b');
        Observer.Observe('line feed', CopyStr(GetLastErrorText(), 1, 40));
        Observer.Observe('holds a line feed', Format(StrPos(GetLastErrorText(), Character(10))));
        Observer.Expect('inside', '''a\tb c'' is not an option. The existing options are: None, OK');
        Observer.Expect('holds a TAB', '3');
        Observer.Expect('line feed', '''a\nb'' is not an option. The existing opt');
        Observer.Expect('holds a line feed', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Statement_RejectedText_German()
    var
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Initialize();
        GlobalLanguage(1031);
        asserterror Evaluate(A, 'bogus');
        GlobalLanguage(1031);
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        GlobalLanguage(1033);
        Observer.Expect('text', '''bogus'' ist keine Option. Die vorhandenen Optionen sind: None, OK, Cancel, LookupOK, LookupCancel, Yes, No, CloseOK, FormHelp, RunObject, RunSystem, Print, Preview, Import, Export, Pdf, Word, Excel, Xml, Parameters, Schedule, PreviewPrint, ExcelDataset');
        Observer.Expect('code', 'InvalidOptionString');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_FormatNumbers_ReadAlike()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ReadNumber(Observer, 'Print', 0);
        ReadNumber(Observer, '9', 0);
        ReadNumber(Observer, '7', 0);
        ReadNumber(Observer, 'bogus', 0);
        ReadNumber(Observer, 'Print', 1);
        ReadNumber(Observer, '9', 1);
        ReadNumber(Observer, '7', 1);
        ReadNumber(Observer, 'bogus', 1);
        ReadNumber(Observer, 'Print', 2);
        ReadNumber(Observer, '9', 2);
        ReadNumber(Observer, '7', 2);
        ReadNumber(Observer, 'bogus', 2);
        ReadNumber(Observer, 'Print', 3);
        ReadNumber(Observer, '9', 3);
        ReadNumber(Observer, '7', 3);
        ReadNumber(Observer, 'bogus', 3);
        ReadNumber(Observer, 'Print', 4);
        ReadNumber(Observer, '9', 4);
        ReadNumber(Observer, '7', 4);
        ReadNumber(Observer, 'bogus', 4);
        ReadNumber(Observer, 'Print', 9);
        ReadNumber(Observer, '9', 9);
        ReadNumber(Observer, '7', 9);
        ReadNumber(Observer, 'bogus', 9);
        ReadNumber(Observer, 'Print', 10);
        ReadNumber(Observer, '9', 10);
        ReadNumber(Observer, '7', 10);
        ReadNumber(Observer, 'bogus', 10);
        Observer.Expect('0 [Print]', 'Yes/Print=11');
        Observer.Expect('0 [9]', 'Yes/RunObject=9');
        Observer.Expect('0 [7]', 'Yes/CloseOK=7');
        Observer.Expect('0 [bogus]', 'No/Yes=5');
        Observer.Expect('1 [Print]', 'Yes/Print=11');
        Observer.Expect('1 [9]', 'Yes/RunObject=9');
        Observer.Expect('1 [7]', 'Yes/CloseOK=7');
        Observer.Expect('1 [bogus]', 'No/Yes=5');
        Observer.Expect('2 [Print]', 'Yes/Print=11');
        Observer.Expect('2 [9]', 'Yes/RunObject=9');
        Observer.Expect('2 [7]', 'Yes/CloseOK=7');
        Observer.Expect('2 [bogus]', 'No/Yes=5');
        Observer.Expect('3 [Print]', 'Yes/Print=11');
        Observer.Expect('3 [9]', 'Yes/RunObject=9');
        Observer.Expect('3 [7]', 'Yes/CloseOK=7');
        Observer.Expect('3 [bogus]', 'No/Yes=5');
        Observer.Expect('4 [Print]', 'Yes/Print=11');
        Observer.Expect('4 [9]', 'Yes/RunObject=9');
        Observer.Expect('4 [7]', 'Yes/CloseOK=7');
        Observer.Expect('4 [bogus]', 'No/Yes=5');
        Observer.Expect('9 [Print]', 'Yes/Print=11');
        Observer.Expect('9 [9]', 'Yes/RunObject=9');
        Observer.Expect('9 [7]', 'Yes/CloseOK=7');
        Observer.Expect('9 [bogus]', 'No/Yes=5');
        Observer.Expect('10 [Print]', 'Yes/Print=11');
        Observer.Expect('10 [9]', 'Yes/RunObject=9');
        Observer.Expect('10 [7]', 'Yes/CloseOK=7');
        Observer.Expect('10 [bogus]', 'No/Yes=5');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_Targets()
    var
        Observer: Codeunit "Probe Observer";
        A: Action;
        List: array[2] of Action;
        Held: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Ok := Evaluate(List[2], 'Print');
        Observer.Observe('array element', Format(Ok) + '/' + Format(List[2]) + '/' + Format(List[1]));
        Ok := Evaluate(GlobalAction, 'Preview');
        Observer.Observe('global', Format(Ok) + '/' + Shown(GlobalAction));
        Ok := ReadVar(A, 'FormHelp');
        Observer.Observe('var parameter', Format(Ok) + '/' + Shown(A));
        Observer.Observe('function result', Shown(Given('RunObject')));
        Observer.Expect('array element', 'Yes/Print/None');
        Observer.Expect('global', 'Yes/Preview=12');
        Observer.Expect('var parameter', 'Yes/FormHelp=8');
        Observer.Expect('function result', 'RunObject=9');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_VariantThatHoldsAnAction_IsRejected()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        Ok: Boolean;
    begin
        Initialize();
        Held := Action::OK;
        Ok := Evaluate(Held, 'Print');
        Observer.Observe('Variant that holds an Action', Format(Ok) + '/' + Format(Held) + '/' + Format(Held.IsAction()));
        Ok := Evaluate(Held, 'OK');
        Observer.Observe('[OK]', Format(Ok) + '/' + Format(Held) + '/' + Format(Held.IsAction()));
        Ok := Evaluate(Held, '1');
        Observer.Observe('[1]', Format(Ok) + '/' + Format(Held) + '/' + Format(Held.IsAction()));
        Ok := Evaluate(Held, '');
        Observer.Observe('[]', Format(Ok) + '/' + Format(Held) + '/' + Format(Held.IsAction()));
        Ok := Evaluate(Held, 'OK', 2);
        Observer.Observe('format number 2', Format(Ok) + '/' + Format(Held));
        ClearLastError();
        asserterror Evaluate(Held, 'Print');
        Observer.Observe('statement', GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Observe('after the error', Format(Held) + '/' + Format(Held.IsAction()));
        Observer.Expect('Variant that holds an Action', 'No/OK/Yes');
        Observer.Expect('[OK]', 'No/OK/Yes');
        Observer.Expect('[1]', 'No/OK/Yes');
        Observer.Expect('[]', 'No/OK/Yes');
        Observer.Expect('format number 2', 'No/OK');
        Observer.Expect('statement', 'NotSupportedType/The type Variant is unknown.');
        Observer.Expect('after the error', 'OK/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Evaluate_AfterAMemberAlCannotName()
    var
        Observer: Codeunit "Probe Observer";
        A: Action;
        Ok: Boolean;
    begin
        Initialize();
        Evaluate(A, 'Print');
        A := Action::OK;
        Observer.Observe('assigned OK', Shown(A));
        Evaluate(A, 'Preview');
        Observer.Observe('read again', Shown(A));
        Ok := Evaluate(A, 'bogus');
        Observer.Observe('rejected text', Format(Ok) + '/' + Shown(A));
        Clear(A);
        Observer.Observe('cleared', Shown(A));
        Observer.Expect('assigned OK', 'OK=1');
        Observer.Expect('read again', 'Preview=12');
        Observer.Expect('rejected text', 'No/Preview=12');
        Observer.Expect('cleared', 'None=0');
        Observer.Verify();
    end;

    [Test]
    procedure HiddenMembers_Uses()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Uses(Observer, 'Print');
        Uses(Observer, 'Preview');
        Uses(Observer, '7');
        Uses(Observer, '8');
        Uses(Observer, 'ExcelDataset');
        Uses(Observer, 'RunObject');
        Observer.Expect('Print', 'Print/Print/IsAction Yes/IsOption No/equal Yes/IndexOf 2/Get Print/key found/case else');
        Observer.Expect('Preview', 'Preview/Preview/IsAction Yes/IsOption No/equal Yes/IndexOf 2/Get Preview/key found/case else');
        Observer.Expect('7', 'CloseOK/CloseOK/IsAction Yes/IsOption No/equal Yes/IndexOf 2/Get CloseOK/key found/case else');
        Observer.Expect('8', 'FormHelp/FormHelp/IsAction Yes/IsOption No/equal Yes/IndexOf 2/Get FormHelp/key found/case else');
        Observer.Expect('ExcelDataset', 'ExcelDataset/ExcelDataset/IsAction Yes/IsOption No/equal Yes/IndexOf 2/Get ExcelDataset/key found/case else');
        Observer.Expect('RunObject', 'RunObject/RunObject/IsAction Yes/IsOption No/equal Yes/IndexOf 2/Get RunObject/key found/case RunObject');
        Observer.Verify();
    end;

    [Test]
    procedure HiddenMembers_EqualNoNamedMember()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Compared(Observer, '7');
        Compared(Observer, '8');
        Compared(Observer, 'RunObject');
        Compared(Observer, 'RunSystem');
        Compared(Observer, 'Print');
        Compared(Observer, 'Preview');
        Observer.Expect('7', 'None No, No No, RunObject No, RunSystem No, not RunObject Yes, in No');
        Observer.Expect('8', 'None No, No No, RunObject No, RunSystem No, not RunObject Yes, in No');
        Observer.Expect('RunObject', 'None No, No No, RunObject Yes, RunSystem No, not RunObject No, in Yes');
        Observer.Expect('RunSystem', 'None No, No No, RunObject No, RunSystem Yes, not RunObject Yes, in Yes');
        Observer.Expect('Print', 'None No, No No, RunObject No, RunSystem No, not RunObject Yes, in No');
        Observer.Expect('Preview', 'None No, No No, RunObject No, RunSystem No, not RunObject Yes, in No');
        Observer.Verify();
    end;

    [Test]
    procedure Members_VariantToOtherTypes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Converted(Observer, 'None');
        Converted(Observer, 'RunObject');
        Converted(Observer, 'RunSystem');
        Converted(Observer, '7');
        Converted(Observer, 'Print');
        Converted(Observer, 'Preview');
        Observer.Expect('None', '0/0/0/0/a');
        Observer.Expect('None into Text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('None into Text|code', 'TypeConversion');
        Observer.Expect('RunObject', '9/9/9/9/j');
        Observer.Expect('RunObject into Text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('RunObject into Text|code', 'TypeConversion');
        Observer.Expect('RunSystem', '10/10/10/10/k');
        Observer.Expect('RunSystem into Text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('RunSystem into Text|code', 'TypeConversion');
        Observer.Expect('7', '7/7/7/7/h');
        Observer.Expect('7 into Text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('7 into Text|code', 'TypeConversion');
        Observer.Expect('Print', '11/11/11/11/11');
        Observer.Expect('Print into Text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('Print into Text|code', 'TypeConversion');
        Observer.Expect('Preview', '12/12/12/12/12');
        Observer.Expect('Preview into Text|text', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.');
        Observer.Expect('Preview into Text|code', 'TypeConversion');
        Observer.Verify();
    end;

    [Test]
    procedure Members_VariantToBoolean()
    var
        Observer: Codeunit "Probe Observer";
        A: Action;
        Held: Variant;
        Bool: Boolean;
    begin
        Initialize();
        Evaluate(A, 'None');
        Held := A;
        Bool := Held;
        Observer.Observe('None', Format(Bool));
        Evaluate(A, 'OK');
        Held := A;
        Bool := Held;
        Observer.Observe('OK', Format(Bool));
        Evaluate(A, 'RunObject');
        Held := A;
        Bool := Held;
        Observer.Observe('RunObject', Format(Bool));
        Evaluate(A, 'Print');
        Held := A;
        Bool := Held;
        Observer.Observe('Print', Format(Bool));
        Observer.Expect('None', 'No');
        Observer.Expect('OK', 'Yes');
        Observer.Expect('RunObject', 'Yes');
        Observer.Expect('Print', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Members_IntoFieldsAndFilters()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Stored(Observer, 'OK');
        Stored(Observer, 'RunObject');
        Stored(Observer, 'RunSystem');
        Stored(Observer, '7');
        Stored(Observer, '8');
        Stored(Observer, 'Print');
        Stored(Observer, 'Preview');
        Observer.Expect('OK', 'Integer 1, range 1, Decimal 1, Option 1, Text OK, filter 1');
        Observer.Expect('RunObject', 'Integer 9, range 9, Decimal 9, Option 9, Text RunObject, filter 9');
        Observer.Expect('RunSystem', 'Integer 10, range 10, Decimal 10, Option 10, Text RunSystem, filter 10');
        Observer.Expect('7', 'Integer 7, range 7, Decimal 7, Option 7, Text CloseOK, filter 7');
        Observer.Expect('8', 'Integer 8, range 8, Decimal 8, Option 8, Text FormHelp, filter 8');
        Observer.Expect('Print', 'Integer 11, range 11, Decimal 11, Option 11, Text Print, filter 11');
        Observer.Expect('Preview', 'Integer 12, range 12, Decimal 12, Option 12, Text Preview, filter 12');
        Observer.Verify();
    end;

    [Test]
    procedure OptionWithTheSameMembers_IsNoAction()
    var
        Observer: Codeunit "Probe Observer";
        Same: Option "None",OK,Cancel,LookupOK,LookupCancel,Yes,No,RunObject,RunSystem;
        Held: Variant;
        Num: Integer;
        Ok: Boolean;
    begin
        Initialize();
        Same := Same::RunObject;
        Held := Same;
        Num := Held;
        Observer.Observe('kind', Format(Held.IsAction()) + '/' + Format(Held.IsOption()));
        Observer.Observe('number', Format(Num));
        Observer.Observe('formats', Format(Same, 0, 0) + '/' + Format(Same, 0, 2) + '/' + Format(Same, 0, 9) + '/' + Format(Held, 0, 0));
        Observer.Observe('string', Format(Same, 0, '<Text>') + '/' + Format(Same, 0, '<Number>') + '/' + Format(Held, 0, '<Text>'));
        Ok := Evaluate(Same, 'Print');
        Observer.Observe('evaluate Print', Format(Ok) + '/' + Format(Same));
        Ok := Evaluate(Same, '7');
        Observer.Observe('evaluate 7', Format(Ok) + '/' + Format(Same));
        Observer.Expect('kind', 'No/Yes');
        Observer.Expect('number', '7');
        Observer.Expect('formats', 'RunObject/7/7/RunObject');
        Observer.Expect('string', 'RunObject/7/RunObject');
        Observer.Expect('evaluate Print', 'No/RunObject');
        Observer.Expect('evaluate 7', 'Yes/RunObject');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfNumbers_IntoAction_Raises()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        Num: Integer;
        Big: BigInteger;
        Dec: Decimal;
        Opt: Option;
        Same: Option "None",OK;
        CodeText: Code[20];
        Letter: Char;
        AnyGuid: Guid;
        Row: Record "ALT Universal";
        Json: JsonObject;
    begin
        Initialize();
        Num := 1;
        Held := Num;
        IntoAction(Observer, 'Integer', Held);
        Big := 1;
        Held := Big;
        IntoAction(Observer, 'BigInteger', Held);
        Dec := 1;
        Held := Dec;
        IntoAction(Observer, 'Decimal', Held);
        Held := true;
        IntoAction(Observer, 'Boolean', Held);
        Opt := 1;
        Held := Opt;
        IntoAction(Observer, 'Option', Held);
        Same := Same::OK;
        Held := Same;
        IntoAction(Observer, 'Option with members', Held);
        Observer.Expect('Integer', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('BigInteger', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Decimal', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Boolean', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Option', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Option with members', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfTexts_IntoAction_Raises()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        Num: Integer;
        Big: BigInteger;
        Dec: Decimal;
        Opt: Option;
        Same: Option "None",OK;
        CodeText: Code[20];
        Letter: Char;
        AnyGuid: Guid;
        Row: Record "ALT Universal";
        Json: JsonObject;
    begin
        Initialize();
        Held := 'OK';
        IntoAction(Observer, 'Text', Held);
        CodeText := 'OK';
        Held := CodeText;
        IntoAction(Observer, 'Code', Held);
        Letter := 'a';
        Held := Letter;
        IntoAction(Observer, 'Char', Held);
        Held := 20250101D;
        IntoAction(Observer, 'Date', Held);
        Held := AnyGuid;
        IntoAction(Observer, 'Guid', Held);
        Held := Enum::"ALT Status"::Draft;
        IntoAction(Observer, 'Enum', Held);
        Observer.Expect('Text', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Code', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Char', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Date', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Guid', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Enum', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfObjects_IntoAction_Raises()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        Num: Integer;
        Big: BigInteger;
        Dec: Decimal;
        Opt: Option;
        Same: Option "None",OK;
        CodeText: Code[20];
        Letter: Char;
        AnyGuid: Guid;
        Row: Record "ALT Universal";
        Json: JsonObject;
    begin
        Initialize();
        Held := Row;
        IntoAction(Observer, 'Record', Held);
        Held := ObjectType::Table;
        IntoAction(Observer, 'ObjectType', Held);
        Held := Verbosity::Error;
        IntoAction(Observer, 'Verbosity', Held);
        Held := PromptMode::Content;
        IntoAction(Observer, 'PromptMode', Held);
        Held := Json;
        IntoAction(Observer, 'JsonObject', Held);
        Held := Action::OK;
        Clear(Held);
        IntoAction(Observer, 'cleared', Held);
        Observer.Expect('Record', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('ObjectType', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('Verbosity', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('PromptMode', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('JsonObject', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Expect('cleared', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Verify();
    end;

    [Test]
    procedure VariantNeverAssigned_IntoAction_Raises()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
    begin
        Initialize();
        IntoAction(Observer, 'never assigned', Held);
        Observer.Expect('never assigned', 'The expression Variant cannot be type-converted to a Action value.|TypeConversion, value Yes');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfAction_IntoAction_KeepsTheMember()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        Other: Variant;
        A: Action;
    begin
        Initialize();
        Held := Action::RunSystem;
        IntoAction(Observer, 'RunSystem', Held);
        Evaluate(A, 'Print');
        Held := A;
        IntoAction(Observer, 'Print', Held);
        Other := Held;
        IntoAction(Observer, 'second Variant', Other);
        Observer.Expect('RunSystem', 'given RunSystem|Dialog, value RunSystem');
        Observer.Expect('Print', 'given Print|Dialog, value Print');
        Observer.Expect('second Variant', 'given Print|Dialog, value Print');
        Observer.Verify();
    end;

    [Test]
    procedure VariantIntoAction_ErrorInGerman()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        A: Action;
    begin
        Initialize();
        Held := 1;
        GlobalLanguage(1031);
        asserterror A := Held;
        GlobalLanguage(1031);
        Observer.Observe('text', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('text', 'Der Ausdruck Variant kann nicht in einen Action-Wert typkonvertiert werden.');
        Observer.Verify();
    end;

    [Test]
    procedure Format_Lengths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Lengths(Observer, 'None');
        Lengths(Observer, 'OK');
        Lengths(Observer, 'RunObject');
        Lengths(Observer, '7');
        Lengths(Observer, 'Print');
        Observer.Expect('None number 0', '[N][None        ][Non][None]');
        Observer.Expect('None number 1', '[N][None        ][Non][None]');
        Observer.Expect('None number 2', '[N][None        ][Non][None]');
        Observer.Expect('None number 9', '[N][None        ][Non][None]');
        Observer.Expect('OK number 0', '[O][OK          ][OK][OK]');
        Observer.Expect('OK number 1', '[O][OK          ][OK][OK]');
        Observer.Expect('OK number 2', '[O][OK          ][OK][OK]');
        Observer.Expect('OK number 9', '[O][OK          ][OK][OK]');
        Observer.Expect('RunObject number 0', '[R][RunObject   ][Run][RunObject]');
        Observer.Expect('RunObject number 1', '[R][RunObject   ][Run][RunObject]');
        Observer.Expect('RunObject number 2', '[R][RunObject   ][Run][RunObject]');
        Observer.Expect('RunObject number 9', '[R][RunObject   ][Run][RunObject]');
        Observer.Expect('7 number 0', '[C][CloseOK     ][Clo][CloseOK]');
        Observer.Expect('7 number 1', '[C][CloseOK     ][Clo][CloseOK]');
        Observer.Expect('7 number 2', '[C][CloseOK     ][Clo][CloseOK]');
        Observer.Expect('7 number 9', '[C][CloseOK     ][Clo][CloseOK]');
        Observer.Expect('Print number 0', '[P][Print       ][Pri][Print]');
        Observer.Expect('Print number 1', '[P][Print       ][Pri][Print]');
        Observer.Expect('Print number 2', '[P][Print       ][Pri][Print]');
        Observer.Expect('Print number 9', '[P][Print       ][Pri][Print]');
        Observer.Verify();
    end;

    [Test]
    procedure Format_StandardNumbersThatDoNotExist_Raise()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        StandardNumber(Observer, 0, 3);
        StandardNumber(Observer, 5, 3);
        StandardNumber(Observer, 0, 4);
        StandardNumber(Observer, 0, 5);
        StandardNumber(Observer, 0, 8);
        StandardNumber(Observer, 0, 10);
        StandardNumber(Observer, 0, 100);
        StandardNumber(Observer, 0, -1);
        StandardNumber(Observer, 5, -1);
        Observer.Expect('0,3|text', 'Standard format number 3 does not exist for the type ''Action''.');
        Observer.Expect('0,3|code', 'InvalidStandardFormat');
        Observer.Expect('5,3|text', 'Standard format number 3 does not exist for the type ''Action''.');
        Observer.Expect('5,3|code', 'InvalidStandardFormat');
        Observer.Expect('0,4|text', 'Standard format number 4 does not exist for the type ''Action''.');
        Observer.Expect('0,4|code', 'InvalidStandardFormat');
        Observer.Expect('0,5|text', 'Standard format number 5 does not exist for the type ''Action''.');
        Observer.Expect('0,5|code', 'InvalidStandardFormat');
        Observer.Expect('0,8|text', 'Standard format number 8 does not exist for the type ''Action''.');
        Observer.Expect('0,8|code', 'InvalidStandardFormat');
        Observer.Expect('0,10|text', 'Standard format number 10 does not exist for the type ''Action''.');
        Observer.Expect('0,10|code', 'InvalidStandardFormat');
        Observer.Expect('0,100|text', 'Standard format number 100 does not exist for the type ''Action''.');
        Observer.Expect('0,100|code', 'InvalidStandardFormat');
        Observer.Expect('0,-1|text', 'Standard format number -1 does not exist for the type ''Action''.');
        Observer.Expect('0,-1|code', 'InvalidStandardFormat');
        Observer.Expect('5,-1|text', 'Standard format number -1 does not exist for the type ''Action''.');
        Observer.Expect('5,-1|code', 'InvalidStandardFormat');
        Observer.Verify();
    end;

    [Test]
    procedure Format_StandardNumberThatDoesNotExist_German()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        GlobalLanguage(1031);
        asserterror Error(Format(Action::OK, 0, 3));
        GlobalLanguage(1031);
        Observer.Observe('text', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('text', 'Die Standardformatnummer 3 ist für den Typ ''Action'' nicht vorhanden.');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_Codes_Raise()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormatString(Observer, Action::OK, '<Text>');
        FormatString(Observer, Action::OK, '<Text,3>');
        FormatString(Observer, Action::OK, '<Text,0>');
        FormatString(Observer, Action::OK, '<Number>');
        FormatString(Observer, Action::OK, '<Number,5>');
        FormatString(Observer, Action::OK, '<Integer>');
        FormatString(Observer, Action::OK, '<Sign>');
        FormatString(Observer, Action::OK, '<Decimals>');
        FormatString(Observer, Action::OK, '<Integer Thousand>');
        FormatString(Observer, Action::OK, '<Char>');
        FormatString(Observer, Action::OK, '<Day>');
        FormatString(Observer, Action::OK, '<Year4>');
        FormatString(Observer, Action::OK, '<Hours24>');
        FormatString(Observer, Action::OK, '<AM/PM>');
        FormatString(Observer, Action::OK, '<Value>');
        FormatString(Observer, Action::OK, '<Name>');
        FormatString(Observer, Action::OK, '<Foo>');
        FormatString(Observer, Action::OK, '<>');
        FormatString(Observer, Action::OK, '<1>');
        FormatString(Observer, Action::OK, '<text>');
        FormatString(Observer, Action::OK, '< Text>');
        Observer.Expect('OK <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('OK <Text,3>', 'invalid <Text,3>|InvalidFormatString');
        Observer.Expect('OK <Text,0>', 'invalid <Text,0>|InvalidFormatString');
        Observer.Expect('OK <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('OK <Number,5>', 'invalid <Number,5>|InvalidFormatString');
        Observer.Expect('OK <Integer>', 'invalid <Integer>|InvalidFormatString');
        Observer.Expect('OK <Sign>', 'invalid <Sign>|InvalidFormatString');
        Observer.Expect('OK <Decimals>', 'invalid <Decimals>|InvalidFormatString');
        Observer.Expect('OK <Integer Thousand>', 'invalid <Integer Thousand>|InvalidFormatString');
        Observer.Expect('OK <Char>', 'invalid <Char>|InvalidFormatString');
        Observer.Expect('OK <Day>', 'invalid <Day>|InvalidFormatString');
        Observer.Expect('OK <Year4>', 'invalid <Year4>|InvalidFormatString');
        Observer.Expect('OK <Hours24>', 'invalid <Hours24>|InvalidFormatString');
        Observer.Expect('OK <AM/PM>', 'invalid <AM/PM>|InvalidFormatString');
        Observer.Expect('OK <Value>', 'invalid <Value>|InvalidFormatString');
        Observer.Expect('OK <Name>', 'invalid <Name>|InvalidFormatString');
        Observer.Expect('OK <Foo>', 'invalid <Foo>|InvalidFormatString');
        Observer.Expect('OK <>', 'invalid <>|InvalidFormatString');
        Observer.Expect('OK <1>', 'invalid <1>|InvalidFormatString');
        Observer.Expect('OK <text>', 'invalid <text>|InvalidFormatString');
        Observer.Expect('OK < Text>', 'invalid < Text>|InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_CodesBesideOthers_Raise()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormatString(Observer, Action::OK, 'x<Text>');
        FormatString(Observer, Action::OK, '<Text>x');
        FormatString(Observer, Action::OK, '<Text><Text>');
        FormatString(Observer, Action::OK, '<Number><Text>');
        FormatString(Observer, Action::OK, '<Standard Format,0><Text>');
        FormatString(Observer, Action::OK, '<Text><Standard Format,0>');
        FormatString(Observer, Action::OK, '<Filler Character,*><Text>');
        FormatString(Observer, Action::OK, '<Number,5><Filler Character,0>');
        FormatString(Observer, Action::OK, '<Sign><Integer><Decimals>');
        FormatString(Observer, Action::OK, '<Day,2>.<Month,2>');
        FormatString(Observer, Action::OK, 'a<b>c');
        FormatString(Observer, Action::OK, '>abc<Text>');
        FormatString(Observer, Action::OK, '<Text>>');
        FormatString(Observer, Action::OK, '<<Text>>');
        Observer.Expect('OK x<Text>', 'invalid x<Text>|InvalidFormatString');
        Observer.Expect('OK <Text>x', 'invalid <Text>x|InvalidFormatString');
        Observer.Expect('OK <Text><Text>', 'invalid <Text><Text>|InvalidFormatString');
        Observer.Expect('OK <Number><Text>', 'invalid <Number><Text>|InvalidFormatString');
        Observer.Expect('OK <Standard Format,0><Text>', 'invalid <Standard Format,0><Text>|InvalidFormatString');
        Observer.Expect('OK <Text><Standard Format,0>', 'invalid <Text><Standard Format,0>|InvalidFormatString');
        Observer.Expect('OK <Filler Character,*><Text>', 'invalid <Filler Character,*><Text>|InvalidFormatString');
        Observer.Expect('OK <Number,5><Filler Character,0>', 'invalid <Number,5><Filler Character,0>|InvalidFormatString');
        Observer.Expect('OK <Sign><Integer><Decimals>', 'invalid <Sign><Integer><Decimals>|InvalidFormatString');
        Observer.Expect('OK <Day,2>.<Month,2>', 'invalid <Day,2>.<Month,2>|InvalidFormatString');
        Observer.Expect('OK a<b>c', 'invalid a<b>c|InvalidFormatString');
        Observer.Expect('OK >abc<Text>', 'invalid >abc<Text>|InvalidFormatString');
        Observer.Expect('OK <Text>>', 'invalid <Text>>|InvalidFormatString');
        Observer.Expect('OK <<Text>>', 'invalid <<Text>>|InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_IncompleteCodes_Raise()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormatString(Observer, Action::OK, '<');
        FormatString(Observer, Action::OK, '<Text');
        FormatString(Observer, Action::OK, 'abc<');
        FormatString(Observer, Action::OK, '<Text>abc<');
        FormatString(Observer, Action::OK, '<Standard Format>');
        FormatString(Observer, Action::OK, '<Standard Format,>');
        FormatString(Observer, Action::OK, '<Standard Format,x>');
        FormatString(Observer, Action::OK, '<Filler Character>');
        FormatString(Observer, Action::OK, '<Precision>');
        FormatString(Observer, Action::OK, '<Precision,x>');
        FormatString(Observer, Action::OK, '<Comma>');
        FormatString(Observer, Action::OK, '<Comma,>');
        Observer.Expect('OK <', 'invalid <|InvalidFormatString');
        Observer.Expect('OK <Text', 'invalid <Text|InvalidFormatString');
        Observer.Expect('OK abc<', 'invalid abc<|InvalidFormatString');
        Observer.Expect('OK <Text>abc<', 'invalid <Text>abc<|InvalidFormatString');
        Observer.Expect('OK <Standard Format>', 'invalid <Standard Format>|InvalidFormatString');
        Observer.Expect('OK <Standard Format,>', 'invalid <Standard Format,>|InvalidFormatString');
        Observer.Expect('OK <Standard Format,x>', 'invalid <Standard Format,x>|InvalidFormatString');
        Observer.Expect('OK <Filler Character>', 'invalid <Filler Character>|InvalidFormatString');
        Observer.Expect('OK <Precision>', 'invalid <Precision>|InvalidFormatString');
        Observer.Expect('OK <Precision,x>', 'invalid <Precision,x>|InvalidFormatString');
        Observer.Expect('OK <Comma>', 'invalid <Comma>|InvalidFormatString');
        Observer.Expect('OK <Comma,>', 'invalid <Comma,>|InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_ServedStrings()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormatString(Observer, Action::OK, '');
        FormatString(Observer, Action::OK, 'abc');
        FormatString(Observer, Action::OK, ' ');
        FormatString(Observer, Action::OK, '>');
        FormatString(Observer, Action::OK, '%1');
        FormatString(Observer, Action::OK, '11');
        FormatString(Observer, Action::OK, '#,##0');
        FormatString(Observer, Action::OK, '<Standard Format,0>');
        FormatString(Observer, Action::OK, '<Standard Format,1>');
        FormatString(Observer, Action::OK, '<Standard Format,2>');
        FormatString(Observer, Action::OK, '<Standard Format,9>');
        FormatString(Observer, Action::OK, '<Standard Format, 1>');
        FormatString(Observer, Action::OK, '<standard format,0>');
        FormatString(Observer, Action::OK, '<Standard Format,0>x');
        FormatString(Observer, Action::OK, 'x<Standard Format,0>');
        FormatString(Observer, Action::OK, '<Standard Format,0><Standard Format,1>');
        FormatString(Observer, Action::OK, '<Filler Character,*>');
        FormatString(Observer, Action::OK, 'a<Filler Character,0>b');
        FormatString(Observer, Action::OK, '<Filler Character, >abc');
        FormatString(Observer, Action::OK, '<Precision,2:2>');
        FormatString(Observer, Action::OK, '<Precision,2:2>x');
        FormatString(Observer, Action::OK, '<Precision,2:2><Standard Format,0>');
        FormatString(Observer, Action::OK, '<Comma,.>');
        FormatString(Observer, Action::OK, '<Comma,,>x');
        FormatString(Observer, Action::OK, '<1000Character,.>');
        Observer.Expect('OK ', 'formatted []');
        Observer.Expect('OK abc', 'formatted [abc]');
        Observer.Expect('OK  ', 'formatted [ ]');
        Observer.Expect('OK >', 'formatted [>]');
        Observer.Expect('OK %1', 'formatted [%1]');
        Observer.Expect('OK 11', 'formatted [11]');
        Observer.Expect('OK #,##0', 'formatted [#,##0]');
        Observer.Expect('OK <Standard Format,0>', 'formatted [OK]');
        Observer.Expect('OK <Standard Format,1>', 'formatted [OK]');
        Observer.Expect('OK <Standard Format,2>', 'formatted [OK]');
        Observer.Expect('OK <Standard Format,9>', 'formatted [OK]');
        Observer.Expect('OK <Standard Format, 1>', 'formatted [OK]');
        Observer.Expect('OK <standard format,0>', 'formatted [OK]');
        Observer.Expect('OK <Standard Format,0>x', 'formatted [OKx]');
        Observer.Expect('OK x<Standard Format,0>', 'formatted [xOK]');
        Observer.Expect('OK <Standard Format,0><Standard Format,1>', 'formatted [OKOK]');
        Observer.Expect('OK <Filler Character,*>', 'formatted []');
        Observer.Expect('OK a<Filler Character,0>b', 'formatted [ab]');
        Observer.Expect('OK <Filler Character, >abc', 'formatted [abc]');
        Observer.Expect('OK <Precision,2:2>', 'formatted []');
        Observer.Expect('OK <Precision,2:2>x', 'formatted [x]');
        Observer.Expect('OK <Precision,2:2><Standard Format,0>', 'formatted [OK]');
        Observer.Expect('OK <Comma,.>', 'formatted []');
        Observer.Expect('OK <Comma,,>x', 'formatted [x]');
        Observer.Expect('OK <1000Character,.>', 'formatted []');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_StandardFormatThatDoesNotExist_NamesNoType()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormatString(Observer, Action::OK, '<Standard Format,3>');
        FormatString(Observer, Action::OK, '<Standard Format,10>');
        Observer.Expect('OK <Standard Format,3>', 'Standard format number 3 does not exist for the type ''None''.|InvalidStandardFormat');
        Observer.Expect('OK <Standard Format,10>', 'Standard format number 10 does not exist for the type ''None''.|InvalidStandardFormat');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_SpellingsOfTheServedCodes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormatString(Observer, Action::OK, '<filler character,*>');
        FormatString(Observer, Action::OK, '<precision,2:2>x');
        FormatString(Observer, Action::OK, '<comma,.>x');
        FormatString(Observer, Action::OK, '<1000character,.>x');
        FormatString(Observer, Action::OK, '<STANDARD FORMAT,0>');
        FormatString(Observer, Action::OK, '<Standard,0>');
        FormatString(Observer, Action::OK, '<StandardFormat,0>');
        FormatString(Observer, Action::OK, '< Standard Format,0>');
        FormatString(Observer, Action::OK, '<Standard  Format,0>');
        FormatString(Observer, Action::OK, '<Standard Format ,0>');
        FormatString(Observer, Action::OK, '<Standard Format,0 >');
        FormatString(Observer, Action::OK, '<Standard Format,+1>');
        FormatString(Observer, Action::OK, '<Standard Format,01>');
        FormatString(Observer, Action::OK, '<Standard Format,1.0>');
        FormatString(Observer, Action::OK, '<Standard Format,0,1>');
        FormatString(Observer, Action::OK, '<Filler,*>x');
        FormatString(Observer, Action::OK, '<Filler Character,ab>x');
        FormatString(Observer, Action::OK, '<Filler Character,>');
        FormatString(Observer, Action::OK, '<Precision,2>x');
        FormatString(Observer, Action::OK, '<Precision,:2>x');
        FormatString(Observer, Action::OK, '<Precision,2:>x');
        FormatString(Observer, Action::OK, '<Precision,2:1>x');
        FormatString(Observer, Action::OK, '<Precision,0:30>x');
        FormatString(Observer, Action::OK, '<Precision, 1:2>x');
        FormatString(Observer, Action::OK, '<Precision,2:2:2>x');
        FormatString(Observer, Action::OK, '<Comma,ab>x');
        FormatString(Observer, Action::OK, '<1000Character>');
        FormatString(Observer, Action::OK, '<1000Character,>');
        FormatString(Observer, Action::OK, '<1000,.>x');
        Observer.Expect('OK <filler character,*>', 'formatted []');
        Observer.Expect('OK <precision,2:2>x', 'formatted [x]');
        Observer.Expect('OK <comma,.>x', 'formatted [x]');
        Observer.Expect('OK <1000character,.>x', 'formatted [x]');
        Observer.Expect('OK <STANDARD FORMAT,0>', 'formatted [OK]');
        Observer.Expect('OK <Standard,0>', 'formatted [OK]');
        Observer.Expect('OK <StandardFormat,0>', 'invalid <StandardFormat,0>|InvalidFormatString');
        Observer.Expect('OK < Standard Format,0>', 'invalid < Standard Format,0>|InvalidFormatString');
        Observer.Expect('OK <Standard  Format,0>', 'invalid <Standard  Format,0>|InvalidFormatString');
        Observer.Expect('OK <Standard Format ,0>', 'invalid <Standard Format ,0>|InvalidFormatString');
        Observer.Expect('OK <Standard Format,0 >', 'formatted [OK]');
        Observer.Expect('OK <Standard Format,+1>', 'formatted [OK]');
        Observer.Expect('OK <Standard Format,01>', 'formatted [OK]');
        Observer.Expect('OK <Standard Format,1.0>', 'invalid <Standard Format,1.0>|InvalidFormatString');
        Observer.Expect('OK <Standard Format,0,1>', 'invalid <Standard Format,0,1>|InvalidFormatString');
        Observer.Expect('OK <Filler,*>x', 'formatted [x]');
        Observer.Expect('OK <Filler Character,ab>x', 'invalid <Filler Character,ab>x|InvalidFormatString');
        Observer.Expect('OK <Filler Character,>', 'invalid <Filler Character,>|InvalidFormatString');
        Observer.Expect('OK <Precision,2>x', 'formatted [x]');
        Observer.Expect('OK <Precision,:2>x', 'formatted [x]');
        Observer.Expect('OK <Precision,2:>x', 'formatted [x]');
        Observer.Expect('OK <Precision,2:1>x', 'formatted [x]');
        Observer.Expect('OK <Precision,0:30>x', 'formatted [x]');
        Observer.Expect('OK <Precision, 1:2>x', 'formatted [x]');
        Observer.Expect('OK <Precision,2:2:2>x', 'invalid <Precision,2:2:2>x|InvalidFormatString');
        Observer.Expect('OK <Comma,ab>x', 'invalid <Comma,ab>x|InvalidFormatString');
        Observer.Expect('OK <1000Character>', 'invalid <1000Character>|InvalidFormatString');
        Observer.Expect('OK <1000Character,>', 'invalid <1000Character,>|InvalidFormatString');
        Observer.Expect('OK <1000,.>x', 'formatted [x]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_StandardFormatThatDoesNotExist_German()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        GlobalLanguage(1031);
        asserterror Error(Format(Action::OK, 0, '<Standard Format,3>'));
        GlobalLanguage(1031);
        Observer.Observe('text', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('text', 'Die Standardformatnummer 3 ist für den Typ ''None'' nicht vorhanden.');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_ShortNamesOfTheServedCodes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormatString(Observer, Action::OK, '<Stan,0>');
        FormatString(Observer, Action::OK, '<St,0>');
        FormatString(Observer, Action::OK, '<S,0>');
        FormatString(Observer, Action::OK, '<Standard F,0>');
        FormatString(Observer, Action::OK, '<Standard Forma,0>');
        FormatString(Observer, Action::OK, '<Std Format,0>');
        FormatString(Observer, Action::OK, '<Fill,*>x');
        FormatString(Observer, Action::OK, '<F,*>x');
        FormatString(Observer, Action::OK, '<Filler Char,*>x');
        FormatString(Observer, Action::OK, '<Prec,2:2>x');
        FormatString(Observer, Action::OK, '<P,2:2>x');
        FormatString(Observer, Action::OK, '<Com,.>x');
        FormatString(Observer, Action::OK, '<C,.>x');
        FormatString(Observer, Action::OK, '<1000Char,.>x');
        FormatString(Observer, Action::OK, '<1,.>x');
        FormatString(Observer, Action::OK, '<Standard>');
        FormatString(Observer, Action::OK, '<standard,2>');
        FormatString(Observer, Action::OK, '<T>');
        FormatString(Observer, Action::OK, '<Num>');
        FormatString(Observer, Action::OK, '<D>');
        FormatString(Observer, Action::OK, '<,0>');
        FormatString(Observer, Action::OK, '< ,0>');
        Observer.Expect('OK <Stan,0>', 'formatted [OK]');
        Observer.Expect('OK <St,0>', 'formatted [OK]');
        Observer.Expect('OK <S,0>', 'formatted [OK]');
        Observer.Expect('OK <Standard F,0>', 'formatted [OK]');
        Observer.Expect('OK <Standard Forma,0>', 'formatted [OK]');
        Observer.Expect('OK <Std Format,0>', 'invalid <Std Format,0>|InvalidFormatString');
        Observer.Expect('OK <Fill,*>x', 'formatted [x]');
        Observer.Expect('OK <F,*>x', 'formatted [x]');
        Observer.Expect('OK <Filler Char,*>x', 'formatted [x]');
        Observer.Expect('OK <Prec,2:2>x', 'formatted [x]');
        Observer.Expect('OK <P,2:2>x', 'formatted [x]');
        Observer.Expect('OK <Com,.>x', 'formatted [x]');
        Observer.Expect('OK <C,.>x', 'formatted [x]');
        Observer.Expect('OK <1000Char,.>x', 'formatted [x]');
        Observer.Expect('OK <1,.>x', 'formatted [x]');
        Observer.Expect('OK <Standard>', 'invalid <Standard>|InvalidFormatString');
        Observer.Expect('OK <standard,2>', 'formatted [OK]');
        Observer.Expect('OK <T>', 'invalid <T>|InvalidFormatString');
        Observer.Expect('OK <Num>', 'invalid <Num>|InvalidFormatString');
        Observer.Expect('OK <D>', 'invalid <D>|InvalidFormatString');
        Observer.Expect('OK <,0>', 'formatted [OK]');
        Observer.Expect('OK < ,0>', 'invalid < ,0>|InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefValue_IntoAction()
    var
        Observer: Codeunit "Probe Observer";
        RowRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        RowRef.Open(Database::"ALT Universal");
        FldRef := RowRef.Field(2);
        FldRef.Value := true;
        FromFieldRef(Observer, 'Boolean field', FldRef);
        FldRef := RowRef.Field(3);
        FldRef.Value := 1;
        FromFieldRef(Observer, 'Integer field', FldRef);
        FldRef := RowRef.Field(4);
        FldRef.Value := 1;
        FromFieldRef(Observer, 'BigInteger field', FldRef);
        FldRef := RowRef.Field(5);
        FldRef.Value := 1;
        FromFieldRef(Observer, 'Decimal field', FldRef);
        FldRef := RowRef.Field(6);
        FldRef.Value := 'OK';
        FromFieldRef(Observer, 'Text field', FldRef);
        FldRef := RowRef.Field(7);
        FldRef.Value := 'OK';
        FromFieldRef(Observer, 'Code field', FldRef);
        FldRef := RowRef.Field(8);
        FldRef.Value := 20250101D;
        FromFieldRef(Observer, 'Date field', FldRef);
        FldRef := RowRef.Field(9);
        FldRef.Value := 120000T;
        FromFieldRef(Observer, 'Time field', FldRef);
        FldRef := RowRef.Field(10);
        FldRef.Value := CreateDateTime(20250101D, 120000T);
        FromFieldRef(Observer, 'DateTime field', FldRef);
        FldRef := RowRef.Field(11);
        FldRef.Value := 1;
        FromFieldRef(Observer, 'Duration field', FldRef);
        FldRef := RowRef.Field(14);
        FldRef.Value := 1;
        FromFieldRef(Observer, 'Option field', FldRef);
        FldRef := RowRef.Field(15);
        FldRef.Value := 1;
        FromFieldRef(Observer, 'Enum field', FldRef);
        Observer.Expect('Boolean field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Integer field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('BigInteger field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Decimal field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Text field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Code field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Date field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDate to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Time field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavTime to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('DateTime field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Duration field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Option field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Expect('Enum field', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to Microsoft.Dynamics.Nav.Types.FormResult.|Conversion, value Yes');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_OtherMembers()
    var
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Initialize();
        Evaluate(A, 'None');
        FormatString(Observer, A, '<Text>');
        FormatString(Observer, A, '<Number>');
        FormatString(Observer, A, '<Standard Format,0>');
        FormatString(Observer, A, '<Standard Format,2>x');
        FormatString(Observer, A, 'abc');
        Evaluate(A, 'RunObject');
        FormatString(Observer, A, '<Text>');
        FormatString(Observer, A, '<Number>');
        FormatString(Observer, A, '<Standard Format,0>');
        FormatString(Observer, A, '<Standard Format,2>x');
        FormatString(Observer, A, 'abc');
        Evaluate(A, '7');
        FormatString(Observer, A, '<Text>');
        FormatString(Observer, A, '<Number>');
        FormatString(Observer, A, '<Standard Format,0>');
        FormatString(Observer, A, '<Standard Format,2>x');
        FormatString(Observer, A, 'abc');
        Evaluate(A, 'Print');
        FormatString(Observer, A, '<Text>');
        FormatString(Observer, A, '<Number>');
        FormatString(Observer, A, '<Standard Format,0>');
        FormatString(Observer, A, '<Standard Format,2>x');
        FormatString(Observer, A, 'abc');
        Evaluate(A, 'Preview');
        FormatString(Observer, A, '<Text>');
        FormatString(Observer, A, '<Number>');
        FormatString(Observer, A, '<Standard Format,0>');
        FormatString(Observer, A, '<Standard Format,2>x');
        FormatString(Observer, A, 'abc');
        Observer.Expect('None <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('None <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('None <Standard Format,0>', 'formatted [None]');
        Observer.Expect('None <Standard Format,2>x', 'formatted [Nonex]');
        Observer.Expect('None abc', 'formatted [abc]');
        Observer.Expect('RunObject <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('RunObject <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('RunObject <Standard Format,0>', 'formatted [RunObject]');
        Observer.Expect('RunObject <Standard Format,2>x', 'formatted [RunObjectx]');
        Observer.Expect('RunObject abc', 'formatted [abc]');
        Observer.Expect('CloseOK <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('CloseOK <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('CloseOK <Standard Format,0>', 'formatted [CloseOK]');
        Observer.Expect('CloseOK <Standard Format,2>x', 'formatted [CloseOKx]');
        Observer.Expect('CloseOK abc', 'formatted [abc]');
        Observer.Expect('Print <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('Print <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('Print <Standard Format,0>', 'formatted [Print]');
        Observer.Expect('Print <Standard Format,2>x', 'formatted [Printx]');
        Observer.Expect('Print abc', 'formatted [abc]');
        Observer.Expect('Preview <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('Preview <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('Preview <Standard Format,0>', 'formatted [Preview]');
        Observer.Expect('Preview <Standard Format,2>x', 'formatted [Previewx]');
        Observer.Expect('Preview abc', 'formatted [abc]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_Lengths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        FormatStringLength(Observer, 5, '<Text>');
        FormatStringLength(Observer, 5, '<Number>');
        FormatStringLength(Observer, 5, '<Standard Format,0>');
        FormatStringLength(Observer, 5, 'abc');
        FormatStringLength(Observer, 5, '');
        FormatStringLength(Observer, 5, '<Precision,2:2>x');
        FormatStringLength(Observer, 5, '<Standard Format,0>x');
        FormatStringLength(Observer, 1, '<Text>');
        FormatStringLength(Observer, 1, '<Number>');
        FormatStringLength(Observer, 1, '<Standard Format,0>');
        FormatStringLength(Observer, 1, 'abc');
        FormatStringLength(Observer, 1, '');
        FormatStringLength(Observer, 1, '<Precision,2:2>x');
        FormatStringLength(Observer, 1, '<Standard Format,0>x');
        FormatStringLength(Observer, -5, '<Text>');
        FormatStringLength(Observer, -5, '<Number>');
        FormatStringLength(Observer, -5, '<Standard Format,0>');
        FormatStringLength(Observer, -5, 'abc');
        FormatStringLength(Observer, -5, '');
        FormatStringLength(Observer, -5, '<Precision,2:2>x');
        FormatStringLength(Observer, -5, '<Standard Format,0>x');
        FormatStringLength(Observer, -1, '<Text>');
        FormatStringLength(Observer, -1, '<Number>');
        FormatStringLength(Observer, -1, '<Standard Format,0>');
        FormatStringLength(Observer, -1, 'abc');
        FormatStringLength(Observer, -1, '');
        FormatStringLength(Observer, -1, '<Precision,2:2>x');
        FormatStringLength(Observer, -1, '<Standard Format,0>x');
        Observer.Expect('5 <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('5 <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('5 <Standard Format,0>', 'formatted [OK   ]');
        Observer.Expect('5 abc', 'formatted [abc  ]');
        Observer.Expect('5 ', 'formatted [     ]');
        Observer.Expect('5 <Precision,2:2>x', 'formatted [x    ]');
        Observer.Expect('5 <Standard Format,0>x', 'formatted [OKx  ]');
        Observer.Expect('1 <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('1 <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('1 <Standard Format,0>', 'formatted [O]');
        Observer.Expect('1 abc', 'formatted [a]');
        Observer.Expect('1 ', 'formatted [ ]');
        Observer.Expect('1 <Precision,2:2>x', 'formatted [x]');
        Observer.Expect('1 <Standard Format,0>x', 'formatted [O]');
        Observer.Expect('-5 <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('-5 <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('-5 <Standard Format,0>', 'formatted [OK]');
        Observer.Expect('-5 abc', 'formatted [abc]');
        Observer.Expect('-5 ', 'formatted []');
        Observer.Expect('-5 <Precision,2:2>x', 'formatted [x]');
        Observer.Expect('-5 <Standard Format,0>x', 'formatted [OKx]');
        Observer.Expect('-1 <Text>', 'invalid <Text>|InvalidFormatString');
        Observer.Expect('-1 <Number>', 'invalid <Number>|InvalidFormatString');
        Observer.Expect('-1 <Standard Format,0>', 'formatted [O]');
        Observer.Expect('-1 abc', 'formatted [a]');
        Observer.Expect('-1 ', 'formatted []');
        Observer.Expect('-1 <Precision,2:2>x', 'formatted [x]');
        Observer.Expect('-1 <Standard Format,0>x', 'formatted [O]');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        List: array[2] of Action;
        Values: List of [Action];
        Held: Variant;
    begin
        Initialize();
        List[1] := Action::OK;
        Values.Add(Action::OK);
        Held := Action::OK;
        GlobalAction := Action::OK;
        asserterror Error(Format(Action::OK, 0, '<Text>'));
        Observer.ObserveError('literal');
        asserterror Error(Format(List[1], 0, '<Text>'));
        Observer.ObserveError('array element');
        asserterror Error(Format(Values.Get(1), 0, '<Text>'));
        Observer.ObserveError('List element');
        asserterror Error(Format(Held, 0, '<Text>'));
        Observer.ObserveError('Variant');
        asserterror Error(Format(GlobalAction, 0, '<Text>'));
        Observer.ObserveError('global');
        asserterror Error(Format(Given('OK'), 0, '<Text>'));
        Observer.ObserveError('function result');
        asserterror Error(Format((Held.IsAction() ? Action::OK : Action::No), 0, '<Text>'));
        Observer.ObserveError('ternary');
        Observer.Expect('literal|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>');
        Observer.Expect('literal|code', 'InvalidFormatString');
        Observer.Expect('array element|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>');
        Observer.Expect('array element|code', 'InvalidFormatString');
        Observer.Expect('List element|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>');
        Observer.Expect('List element|code', 'InvalidFormatString');
        Observer.Expect('Variant|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>');
        Observer.Expect('Variant|code', 'InvalidFormatString');
        Observer.Expect('global|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>');
        Observer.Expect('global|code', 'InvalidFormatString');
        Observer.Expect('function result|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>');
        Observer.Expect('function result|code', 'InvalidFormatString');
        Observer.Expect('ternary|text', 'An invalid field or attribute has been specified for the ''Format'' property.\\<Text>');
        Observer.Expect('ternary|code', 'InvalidFormatString');
        Observer.Verify();
    end;

    [Test]
    procedure FormatString_ErrorInGerman()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        GlobalLanguage(1031);
        asserterror Error(Format(Action::OK, 0, '<Text>'));
        GlobalLanguage(1031);
        Observer.Observe('text', GetLastErrorText());
        GlobalLanguage(1033);
        Observer.Expect('text', 'Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Text>');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
        Clear(GlobalAction);
    end;

    // The member's text and its number.
    local procedure Shown(Value: Action): Text
    var
        Held: Variant;
        Num: Integer;
    begin
        Held := Value;
        Num := Held;
        exit(Format(Value) + '=' + Format(Num));
    end;

    local procedure Character(Number: Integer): Text
    var
        Result: Text[1];
    begin
        Result[1] := Number;
        exit(Result);
    end;

    local procedure Read(var Observer: Codeunit "Probe Observer"; Txt: Text)
    var
        A: Action;
        Ok: Boolean;
    begin
        A := Action::Yes;
        Ok := Evaluate(A, Txt);
        Observer.Observe('[' + Txt + ']', Format(Ok) + '/' + Shown(A));
    end;

    local procedure ReadNumber(var Observer: Codeunit "Probe Observer"; Txt: Text; FormatNumber: Integer)
    var
        A: Action;
        Ok: Boolean;
    begin
        A := Action::Yes;
        Ok := Evaluate(A, Txt, FormatNumber);
        Observer.Observe(Format(FormatNumber) + ' [' + Txt + ']', Format(Ok) + '/' + Shown(A));
    end;

    local procedure Around(var Observer: Codeunit "Probe Observer"; Name: Text; Number: Integer)
    var
        A: Action;
        Result: Text;
        Ok: Boolean;
    begin
        A := Action::Yes;
        Ok := Evaluate(A, Character(Number) + 'Print');
        Result := 'before ' + Format(Ok) + '/' + Format(A);
        A := Action::Yes;
        Ok := Evaluate(A, '1' + Character(Number));
        Result += ', after ' + Format(Ok) + '/' + Format(A);
        A := Action::Yes;
        Ok := Evaluate(A, Character(Number));
        Result += ', alone ' + Format(Ok) + '/' + Format(A);
        Observer.Observe(Name, Result);
    end;

    local procedure ReadStatement(var Observer: Codeunit "Probe Observer"; Txt: Text)
    var
        A: Action;
    begin
        A := Action::Yes;
        asserterror begin
            Evaluate(A, Txt);
            Error('read %1', Shown(A));
        end;
        Observer.ObserveError('[' + Txt + ']');
        Observer.Observe('[' + Txt + '] value', Shown(A));
    end;

    local procedure ReadVar(var A: Action; Txt: Text): Boolean
    begin
        exit(Evaluate(A, Txt));
    end;

    local procedure Given(Txt: Text) Result: Action
    begin
        Evaluate(Result, Txt);
    end;

    local procedure Uses(var Observer: Codeunit "Probe Observer"; Txt: Text)
    var
        A: Action;
        Copied: Action;
        Values: List of [Action];
        Names: Dictionary of [Action, Text];
        Held: Variant;
        Branch: Text;
    begin
        Evaluate(A, Txt);
        Copied := A;
        Held := A;
        Values.Add(Action::OK);
        Values.Add(A);
        Names.Add(A, 'found');
        case A of
            Action::None, Action::OK:
                Branch := 'None or OK';
            Action::RunObject:
                Branch := 'RunObject';
            Action::RunSystem:
                Branch := 'RunSystem';
            else
                Branch := 'else';
        end;
        Observer.Observe(Txt, StrSubstNo('%1', A) + '/' + Format(Held) + '/IsAction ' + Format(Held.IsAction()) + '/IsOption ' + Format(Held.IsOption()) + '/equal ' + Format(A = Copied)
            + '/IndexOf ' + Format(Values.IndexOf(Copied)) + '/Get ' + Format(Values.Get(2)) + '/key ' + Names.Get(Copied) + '/case ' + Branch);
    end;

    local procedure Compared(var Observer: Codeunit "Probe Observer"; Txt: Text)
    var
        A: Action;
    begin
        Evaluate(A, Txt);
        Observer.Observe(Txt, 'None ' + Format(A = Action::None) + ', No ' + Format(A = Action::No) + ', RunObject ' + Format(A = Action::RunObject) + ', RunSystem ' + Format(A = Action::RunSystem)
            + ', not RunObject ' + Format(A <> Action::RunObject) + ', in ' + Format(A in [Action::RunObject, Action::RunSystem]));
    end;

    local procedure Converted(var Observer: Codeunit "Probe Observer"; Txt: Text)
    var
        A: Action;
        Held: Variant;
        Num: Integer;
        Big: BigInteger;
        Dec: Decimal;
        Opt: Option;
        Members: Option a,b,c,d,e,f,g,h,i,j,k;
        Txt2: Text;
    begin
        Evaluate(A, Txt);
        Held := A;
        Num := Held;
        Big := Held;
        Dec := Held;
        Opt := Held;
        Members := Held;
        Observer.Observe(Txt, Format(Num) + '/' + Format(Big) + '/' + Format(Dec) + '/' + Format(Opt) + '/' + Format(Members));
        asserterror Txt2 := Held;
        Observer.ObserveError(Txt + ' into Text');
    end;

    local procedure Stored(var Observer: Codeunit "Probe Observer"; Txt: Text)
    var
        Row: Record "ALT Universal";
        RowRef: RecordRef;
        FldRef: FieldRef;
        A: Action;
        Held: Variant;
        Result: Text;
    begin
        Evaluate(A, Txt);
        Held := A;
        RowRef.Open(Database::"ALT Universal");
        FldRef := RowRef.Field(Row.FieldNo("Integer Field"));
        FldRef.Value := A;
        Result := 'Integer ' + Format(FldRef.Value);
        FldRef.SetRange(A);
        Result += ', range ' + FldRef.GetFilter();
        FldRef := RowRef.Field(Row.FieldNo("Decimal Field"));
        FldRef.Value := A;
        Result += ', Decimal ' + Format(FldRef.Value);
        FldRef := RowRef.Field(Row.FieldNo("Option Field"));
        FldRef.Value := A;
        Result += ', Option ' + Format(FldRef.Value, 0, 2);
        FldRef := RowRef.Field(Row.FieldNo("Text Field"));
        FldRef.Value := A;
        Result += ', Text ' + Format(FldRef.Value);
        Row.SetFilter("Integer Field", '%1', Held);
        Result += ', filter ' + Row.GetFilter("Integer Field");
        Observer.Observe(Txt, Result);
    end;

    local procedure FromFieldRef(var Observer: Codeunit "Probe Observer"; Name: Text; FldRef: FieldRef)
    var
        A: Action;
    begin
        A := Action::Yes;
        asserterror begin
            A := FldRef.Value;
            Error('given %1', A);
        end;
        Observer.Observe(Name, GetLastErrorText() + '|' + GetLastErrorCode() + ', value ' + Format(A));
    end;

    local procedure Parameter(Value: Action): Text
    begin
        exit(Format(Value));
    end;

    local procedure ResultOf(Held: Variant): Action
    begin
        exit(Held);
    end;

    // The Variant into a variable, a parameter, a function result and an array element: each text that is not the variable's.
    local procedure IntoAction(var Observer: Codeunit "Probe Observer"; Name: Text; Held: Variant)
    var
        A: Action;
        List: array[2] of Action;
        First: Text;
        Results: List of [Text];
        Result: Text;
    begin
        A := Action::Yes;
        asserterror begin
            A := Held;
            Error('given %1', A);
        end;
        First := GetLastErrorText() + '|' + GetLastErrorCode();
        asserterror Error('given ' + Parameter(Held));
        Results.Add('parameter ' + GetLastErrorText() + '|' + GetLastErrorCode());
        asserterror Error('given ' + Format(ResultOf(Held)));
        Results.Add('result ' + GetLastErrorText() + '|' + GetLastErrorCode());
        asserterror begin
            List[1] := Held;
            Error('given %1', List[1]);
        end;
        Results.Add('element ' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe(Name, First + ', value ' + Format(A));
        foreach Result in Results do
            if not Result.EndsWith(First) then
                Observer.Observe(Name + ' elsewhere', Result);
    end;

    local procedure Lengths(var Observer: Codeunit "Probe Observer"; Txt: Text)
    var
        A: Action;
        Length: Integer;
        Number: Integer;
        Result: Text;
    begin
        Evaluate(A, Txt);
        foreach Number in NumberList(0, 1, 2, 9) do begin
            Result := '';
            foreach Length in NumberList(1, 12, -3, -12) do
                Result += '[' + Format(A, Length, Number) + ']';
            Observer.Observe(Txt + ' number ' + Format(Number), Result);
        end;
    end;

    local procedure NumberList(First: Integer; Second: Integer; Third: Integer; Fourth: Integer) Result: List of [Integer]
    begin
        Result.Add(First);
        Result.Add(Second);
        Result.Add(Third);
        Result.Add(Fourth);
    end;

    local procedure StandardNumber(var Observer: Codeunit "Probe Observer"; Length: Integer; Number: Integer)
    begin
        asserterror Error('formatted %1', Format(Action::OK, Length, Number));
        Observer.ObserveError(Format(Length) + ',' + Format(Number));
    end;

    local procedure FormatString(var Observer: Codeunit "Probe Observer"; A: Action; Txt: Text)
    begin
        asserterror Error('formatted [%1]', Format(A, 0, Txt));
        Observer.Observe(Format(A) + ' ' + Txt, Outcome());
    end;

    // 'invalid' and the code stand for the error text that FormatString_Sources has in full; a served format string raises 'formatted [..]'.
    local procedure Outcome(): Text
    var
        Invalid: Label 'An invalid field or attribute has been specified for the ''Format'' property.\\', Locked = true;
    begin
        if GetLastErrorCode() = 'Dialog' then
            exit(GetLastErrorText());
        if GetLastErrorText().StartsWith(Invalid) then
            exit('invalid ' + CopyStr(GetLastErrorText(), StrLen(Invalid) + 1) + '|' + GetLastErrorCode());
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure FormatStringLength(var Observer: Codeunit "Probe Observer"; Length: Integer; Txt: Text)
    begin
        asserterror Error('formatted [%1]', Format(Action::OK, Length, Txt));
        Observer.Observe(Format(Length) + ' ' + Txt, Outcome());
    end;
}
