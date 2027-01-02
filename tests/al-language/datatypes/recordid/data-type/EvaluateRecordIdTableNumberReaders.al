// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 97411-97413 (EvaluateRecordIdTableNumber.al), 50000 "ALT Shape 00" (Integer key), 3 "Payment Terms"
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three, equal; confirmed by the corpus CI matrix); every literal asserted below is what BC produced.
// Facts: Evaluate(RecordId, '<number>: <key>') when no table has that number (98765, 99998, 99999, 12345, 49999, 1, 100000, 1999999999, 2000000000, 2147483647):
//   always true, Format and Format(R, 0, 9) give 'Table <number>', TableNo is the number, whatever the key text is (letters, digits, both, a dash, a blank,
//   quotes, an unclosed quote, empty values, two values, a long key, no key). 2147483648 is false.
//   A number of an existing table with a key that does not fit (wrong type, too long, too many values, unclosed quote) is false and leaves R empty;
//   an empty unquoted value of a Code field reads as "" and of an Integer field as 0.
//   Readers of each result: Record.Get(R) with the result used is false with no last error; as a statement it raises "A RecordID from table '<name>' cannot
//   be used with a record from table 'SSX Row'." (name empty for a missing table) or RecordNotFound. RecordRef.Get(R) with the result used is false and, for a
//   missing table, leaves a MetadataNotFound last error; as a statement it raises MetadataNotFound. Long platform texts are reduced to a marker by Err().
//   The numbers without a table are chosen with no table in the corpus apps; 50000 is the shape table.
//   NumberForms tests (codeunit's end, al-runner issue 10765): the number is read alike with and without a table: blanks and tabs around it and after the colon, no blank
//   after the colon, leading zeros, a plus sign, double quotes and the word Table in any case in front; brackets from BC 28 only. A blank after the plus, a minus sign,
//   a decimal point, a thousands separator and an exponent give false. Equal with the result used, as a statement and with the format numbers 1, 2 and 9.
//   A number without a table answers true and still leaves the MetadataNotFound last error, with no call stack; GetLastErrorText(true) gives its text.
// Probe of the NumberForms tests: observed on BC 27.5 and 28.5 (local containers); BC 29.0 by the corpus CI matrix.
// BC versions: 27, 28, 29

codeunit 97458 "SSX Evaluate RecordId Readers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // One text: Evaluate's result, Format(R), Format(R, 0, 9), TableNo, then the readers Record.Get(R) and RecordRef.Get(R).
    local procedure Ev(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
    begin
        Clear(R);
        Ok := Evaluate(R, Txt);
        O.Observe(Name, Format(Ok) + '|' + Format(R) + '|' + Format(R, 0, 9) + '|' + Format(R.TableNo()));
        Readers(O, Name, R);
    end;

    local procedure Readers(var O: Codeunit "Probe Observer"; Name: Text; R: RecordId)
    var
        Rec: Record "SSX Row";
        RR: RecordRef;
        Found: Boolean;
    begin
        ClearLastError();
        if TryRecGet(Rec, R, Found) then
            O.Observe(Name + ' rec get used', Format(Found) + '|' + Rec.Code + '|' + GetLastErrorText())
        else
            O.Observe(Name + ' rec get used', 'err:' + GetLastErrorCode() + '|' + GetLastErrorText());
        Clear(Rec);
        ClearLastError();
        if TryRecGetStmt(Rec, R) then
            O.Observe(Name + ' rec get stmt', 'ok|' + Rec.Code)
        else
            O.Observe(Name + ' rec get stmt', 'err:' + GetLastErrorCode() + '|' + GetLastErrorText());
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe(Name + ' ref get unopened', Format(Found) + '|' + Format(RR.Number()) + '|' + Err(R))
        else
            O.Observe(Name + ' ref get unopened', 'err:' + Err(R));
        Clear(RR);
        RR.Open(Database::"SSX Row");
        ClearLastError();
        if TryRefGet(RR, R, Found) then
            O.Observe(Name + ' ref get open row', Format(Found) + '|' + Format(RR.Number()) + '|' + Err(R))
        else
            O.Observe(Name + ' ref get open row', 'err:' + Err(R));
        RR.Close();
        Clear(RR);
        ClearLastError();
        if TryRefGetStmt(RR, R) then
            O.Observe(Name + ' ref get stmt', 'ok|' + Format(RR.Number()))
        else
            O.Observe(Name + ' ref get stmt', 'err:' + Err(R));
    end;

    // The last error: empty, or its code and text. Three long platform texts that name the missing table are shortened to a marker.
    local procedure Err(R: RecordId): Text
    var
        T: Text;
    begin
        T := GetLastErrorText();
        if T = '' then
            exit('');
        if StrPos(T, 'The metadata object Table ' + Format(R.TableNo()) + ' was not found.') > 0 then
            T := '<metadata object not found>';
        if StrPos(T, 'The system metadata object Table ' + Format(R.TableNo()) + ' was not found.') > 0 then
            T := '<system metadata object not found>';
        if StrPos(T, 'You tried to invoke the Table object with the ID ' + Format(R.TableNo()) + ' from the object') = 1 then
            T := '<tried to invoke missing table>';
        exit(GetLastErrorCode() + '|' + T);
    end;

    [TryFunction]
    local procedure TryRecGet(var Rec: Record "SSX Row"; R: RecordId; var Found: Boolean)
    begin
        Found := Rec.Get(R);
    end;

    [TryFunction]
    local procedure TryRecGetStmt(var Rec: Record "SSX Row"; R: RecordId)
    begin
        Rec.Get(R);
    end;

    [TryFunction]
    local procedure TryRefGet(var RR: RecordRef; R: RecordId; var Found: Boolean)
    begin
        Found := RR.Get(R);
    end;

    [TryFunction]
    local procedure TryRefGetStmt(var RR: RecordRef; R: RecordId)
    begin
        RR.Get(R);
    end;

    local procedure Setup()
    var
        Row: Record "SSX Row";
    begin
        Row.DeleteAll();
        Row.Code := 'E1';
        Row.Insert();
    end;

    [Test]
    procedure RecordId_NoTable_KeysAndReaders_A()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, 'existing row control', '97411: E1');
        Ev(O, '99999 E1', '99999: E1');
        Ev(O, '99999 digit key', '99999: 7');
        O.Expect('existing row control', 'Yes|SSX Row: E1|SSX Row: E1|97411');
        O.Expect('existing row control rec get used', 'Yes|E1|');
        O.Expect('existing row control rec get stmt', 'ok|E1');
        O.Expect('existing row control ref get unopened', 'Yes|97411|');
        O.Expect('existing row control ref get open row', 'Yes|97411|');
        O.Expect('existing row control ref get stmt', 'ok|97411');
        O.Expect('99999 E1', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 E1 rec get used', 'No||');
        O.Expect('99999 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 E1 ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 E1 ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 digit key', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 digit key rec get used', 'No||');
        O.Expect('99999 digit key rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 digit key ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 digit key ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 digit key ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_KeysAndReaders_B()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '99999 upper letters', '99999: ABC');
        Ev(O, '99999 lower letters', '99999: abc');
        Ev(O, '99999 letters and digits', '99999: A1B2');
        O.Expect('99999 upper letters', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 upper letters rec get used', 'No||');
        O.Expect('99999 upper letters rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 upper letters ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 upper letters ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 upper letters ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 lower letters', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 lower letters rec get used', 'No||');
        O.Expect('99999 lower letters rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 lower letters ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 lower letters ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 lower letters ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 letters and digits', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 letters and digits rec get used', 'No||');
        O.Expect('99999 letters and digits rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 letters and digits ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 letters and digits ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 letters and digits ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_OtherKeyShapes_A()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '99999 digit first', '99999: 1A');
        Ev(O, '99999 dash', '99999: E-1');
        Ev(O, '99999 blank inside', '99999: E 1');
        O.Expect('99999 digit first', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 digit first rec get used', 'No||');
        O.Expect('99999 digit first rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 digit first ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 digit first ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 digit first ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 dash', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 dash rec get used', 'No||');
        O.Expect('99999 dash rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 dash ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 dash ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 dash ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 blank inside', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 blank inside rec get used', 'No||');
        O.Expect('99999 blank inside rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 blank inside ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 blank inside ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 blank inside ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_OtherKeyShapes_B()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '99999 quoted', '99999: "E1"');
        Ev(O, '99999 two values', '99999: A,5');
        Ev(O, '99999 long key', '99999: ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789');
        O.Expect('99999 quoted', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 quoted rec get used', 'No||');
        O.Expect('99999 quoted rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 quoted ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 quoted ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 quoted ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 two values', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 two values rec get used', 'No||');
        O.Expect('99999 two values rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 two values ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 two values ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 two values ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 long key', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 long key rec get used', 'No||');
        O.Expect('99999 long key rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 long key ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 long key ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 long key ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_EmptyAndQuote_A()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '99999 empty key', '99999: ');
        Ev(O, '99999 number only', '99999');
        Ev(O, '99999 unclosed quote', '99999: "A');
        O.Expect('99999 empty key', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 empty key rec get used', 'No||');
        O.Expect('99999 empty key rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 empty key ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 empty key ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 empty key ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 number only', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 number only rec get used', 'No||');
        O.Expect('99999 number only rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 number only ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 number only ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 number only ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 unclosed quote', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 unclosed quote rec get used', 'No||');
        O.Expect('99999 unclosed quote rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 unclosed quote ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 unclosed quote ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 unclosed quote ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_EmptyAndQuote_B()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '99999 empty first value', '99999: ,5');
        Ev(O, '99999 empty last value', '99999: A,');
        Ev(O, '99999 comma only', '99999: ,');
        O.Expect('99999 empty first value', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 empty first value rec get used', 'No||');
        O.Expect('99999 empty first value rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 empty first value ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 empty first value ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 empty first value ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 empty last value', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 empty last value rec get used', 'No||');
        O.Expect('99999 empty last value rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 empty last value ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 empty last value ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 empty last value ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99999 comma only', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('99999 comma only rec get used', 'No||');
        O.Expect('99999 comma only rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99999 comma only ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 comma only ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99999 comma only ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_Numbers_A()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '98765 E1', '98765: E1');
        Ev(O, '98765 digit key', '98765: 7');
        Ev(O, '99998 E1', '99998: E1');
        O.Expect('98765 E1', 'Yes|Table 98765|Table 98765|98765');
        O.Expect('98765 E1 rec get used', 'No||');
        O.Expect('98765 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('98765 E1 ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('98765 E1 ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('98765 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('98765 digit key', 'Yes|Table 98765|Table 98765|98765');
        O.Expect('98765 digit key rec get used', 'No||');
        O.Expect('98765 digit key rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('98765 digit key ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('98765 digit key ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('98765 digit key ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('99998 E1', 'Yes|Table 99998|Table 99998|99998');
        O.Expect('99998 E1 rec get used', 'No||');
        O.Expect('99998 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('99998 E1 ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('99998 E1 ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('99998 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_Numbers_B()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '12345 E1', '12345: E1');
        Ev(O, '49999 E1', '49999: E1');
        Ev(O, '1 E1', '1: E1');
        O.Expect('12345 E1', 'Yes|Table 12345|Table 12345|12345');
        O.Expect('12345 E1 rec get used', 'No||');
        O.Expect('12345 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('12345 E1 ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('12345 E1 ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('12345 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('49999 E1', 'Yes|Table 49999|Table 49999|49999');
        O.Expect('49999 E1 rec get used', 'No||');
        O.Expect('49999 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('49999 E1 ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('49999 E1 ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('49999 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('1 E1', 'Yes|Table 1|Table 1|1');
        O.Expect('1 E1 rec get used', 'No||');
        O.Expect('1 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('1 E1 ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('1 E1 ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('1 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_BigNumbers_A()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '100000 E1', '100000: E1');
        Ev(O, '1999999999 E1', '1999999999: E1');
        Ev(O, '2000000000 E1', '2000000000: E1');
        O.Expect('100000 E1', 'Yes|Table 100000|Table 100000|100000');
        O.Expect('100000 E1 rec get used', 'No||');
        O.Expect('100000 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('100000 E1 ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('100000 E1 ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('100000 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('1999999999 E1', 'Yes|Table 1999999999|Table 1999999999|1999999999');
        O.Expect('1999999999 E1 rec get used', 'No||');
        O.Expect('1999999999 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('1999999999 E1 ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('1999999999 E1 ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('1999999999 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('2000000000 E1', 'Yes|Table 2000000000|Table 2000000000|2000000000');
        O.Expect('2000000000 E1 rec get used', 'No||');
        O.Expect('2000000000 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('2000000000 E1 ref get unopened', 'No|0|MetadataNotFound|<system metadata object not found>');
        O.Expect('2000000000 E1 ref get open row', 'No|97411|MetadataNotFound|<system metadata object not found>');
        O.Expect('2000000000 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_BigNumbers_B()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '2147483647 E1', '2147483647: E1');
        Ev(O, '2147483648 E1', '2147483648: E1');
        Ev(O, '12345 digit key', '12345: 7');
        O.Expect('2147483647 E1', 'Yes|Table 2147483647|Table 2147483647|2147483647');
        O.Expect('2147483647 E1 rec get used', 'No||');
        O.Expect('2147483647 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('2147483647 E1 ref get unopened', 'No|0|MetadataNotFound|<system metadata object not found>');
        O.Expect('2147483647 E1 ref get open row', 'No|97411|MetadataNotFound|<system metadata object not found>');
        O.Expect('2147483647 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('2147483648 E1', 'No|||0');
        O.Expect('2147483648 E1 rec get used', 'No||');
        O.Expect('2147483648 E1 rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('2147483648 E1 ref get unopened', 'No|0|');
        O.Expect('2147483648 E1 ref get open row', 'No|97411|');
        O.Expect('2147483648 E1 ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('12345 digit key', 'Yes|Table 12345|Table 12345|12345');
        O.Expect('12345 digit key rec get used', 'No||');
        O.Expect('12345 digit key rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('12345 digit key ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('12345 digit key ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('12345 digit key ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_BadKeys_A()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '50000 E1 (integer key table)', '50000: E1');
        Ev(O, '50000 digit key', '50000: 7');
        Ev(O, '97413 abc', '97413: abc');
        O.Expect('50000 E1 (integer key table)', 'No|||0');
        O.Expect('50000 E1 (integer key table) rec get used', 'No||');
        O.Expect('50000 E1 (integer key table) rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('50000 E1 (integer key table) ref get unopened', 'No|0|');
        O.Expect('50000 E1 (integer key table) ref get open row', 'No|97411|');
        O.Expect('50000 E1 (integer key table) ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('50000 digit key', 'Yes|ALT Shape 00: 7|ALT Shape 00: 7|50000');
        O.Expect('50000 digit key rec get used', 'No||');
        O.Expect('50000 digit key rec get stmt', 'err:DB:Ok|A RecordID from table ''ALT Shape 00'' cannot be used with a record from table ''SSX Row''.');
        O.Expect('50000 digit key ref get unopened', 'No|0|');
        O.Expect('50000 digit key ref get open row', 'No|97411|');
        O.Expect('50000 digit key ref get stmt', 'err:DB:RecordNotFound|The ALT Shape 00 does not exist. Identification fields and values: Id=''7''');
        O.Expect('97413 abc', 'No|||0');
        O.Expect('97413 abc rec get used', 'No||');
        O.Expect('97413 abc rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97413 abc ref get unopened', 'No|0|');
        O.Expect('97413 abc ref get open row', 'No|97411|');
        O.Expect('97413 abc ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_BadKeys_B()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '97413 letters and digits', '97413: 7a');
        Ev(O, '97413 decimal', '97413: 1.5');
        Ev(O, '3 key too long', '3: 12345678901');
        O.Expect('97413 letters and digits', 'No|||0');
        O.Expect('97413 letters and digits rec get used', 'No||');
        O.Expect('97413 letters and digits rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97413 letters and digits ref get unopened', 'No|0|');
        O.Expect('97413 letters and digits ref get open row', 'No|97411|');
        O.Expect('97413 letters and digits ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('97413 decimal', 'No|||0');
        O.Expect('97413 decimal rec get used', 'No||');
        O.Expect('97413 decimal rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97413 decimal ref get unopened', 'No|0|');
        O.Expect('97413 decimal ref get open row', 'No|97411|');
        O.Expect('97413 decimal ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('3 key too long', 'No|||0');
        O.Expect('3 key too long rec get used', 'No||');
        O.Expect('3 key too long rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('3 key too long ref get unopened', 'No|0|');
        O.Expect('3 key too long ref get open row', 'No|97411|');
        O.Expect('3 key too long ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_QuoteAndEmpty_A()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '97411 letters and digits', '97411: A1B2');
        Ev(O, '97411 two values', '97411: E1,E2');
        Ev(O, '97411 unclosed quote', '97411: "A');
        O.Expect('97411 letters and digits', 'Yes|SSX Row: A1B2|SSX Row: A1B2|97411');
        O.Expect('97411 letters and digits rec get used', 'No||');
        O.Expect('97411 letters and digits rec get stmt', 'err:DB:RecordNotFound|The SSX Row does not exist. Identification fields and values: Code=''A1B2''');
        O.Expect('97411 letters and digits ref get unopened', 'No|0|');
        O.Expect('97411 letters and digits ref get open row', 'No|97411|');
        O.Expect('97411 letters and digits ref get stmt', 'err:DB:RecordNotFound|The SSX Row does not exist. Identification fields and values: Code=''A1B2''');
        O.Expect('97411 two values', 'No|||0');
        O.Expect('97411 two values rec get used', 'No||');
        O.Expect('97411 two values rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97411 two values ref get unopened', 'No|0|');
        O.Expect('97411 two values ref get open row', 'No|97411|');
        O.Expect('97411 two values ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('97411 unclosed quote', 'No|||0');
        O.Expect('97411 unclosed quote rec get used', 'No||');
        O.Expect('97411 unclosed quote rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97411 unclosed quote ref get unopened', 'No|0|');
        O.Expect('97411 unclosed quote ref get open row', 'No|97411|');
        O.Expect('97411 unclosed quote ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_QuoteAndEmpty_B()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, 'name unclosed quote', 'SSX Row: "A');
        Ev(O, '97412 unclosed quote', '97412: "A,5');
        Ev(O, 'unclosed quote around number', '"97411: E1');
        O.Expect('name unclosed quote', 'No|||0');
        O.Expect('name unclosed quote rec get used', 'No||');
        O.Expect('name unclosed quote rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('name unclosed quote ref get unopened', 'No|0|');
        O.Expect('name unclosed quote ref get open row', 'No|97411|');
        O.Expect('name unclosed quote ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('97412 unclosed quote', 'No|||0');
        O.Expect('97412 unclosed quote rec get used', 'No||');
        O.Expect('97412 unclosed quote rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97412 unclosed quote ref get unopened', 'No|0|');
        O.Expect('97412 unclosed quote ref get open row', 'No|97411|');
        O.Expect('97412 unclosed quote ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('unclosed quote around number', 'No|||0');
        O.Expect('unclosed quote around number rec get used', 'No||');
        O.Expect('unclosed quote around number rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('unclosed quote around number ref get unopened', 'No|0|');
        O.Expect('unclosed quote around number ref get open row', 'No|97411|');
        O.Expect('unclosed quote around number ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_EmptyValues_A()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, '97412 empty last value', '97412: A,');
        Ev(O, '97412 empty first value', '97412: ,5');
        Ev(O, '97412 comma only', '97412: ,');
        O.Expect('97412 empty last value', 'Yes|SSX Composite: A|SSX Composite: A|97412');
        O.Expect('97412 empty last value rec get used', 'No||');
        O.Expect('97412 empty last value rec get stmt', 'err:DB:Ok|A RecordID from table ''SSX Composite'' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97412 empty last value ref get unopened', 'No|0|');
        O.Expect('97412 empty last value ref get open row', 'No|97411|');
        O.Expect('97412 empty last value ref get stmt', 'err:DB:RecordNotFound|The SSX Composite does not exist. Identification fields and values: Code=''A'',Line=''0''');
        O.Expect('97412 empty first value', 'Yes|SSX Composite: "",5|SSX Composite: "",5|97412');
        O.Expect('97412 empty first value rec get used', 'No||');
        O.Expect('97412 empty first value rec get stmt', 'err:DB:Ok|A RecordID from table ''SSX Composite'' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97412 empty first value ref get unopened', 'No|0|');
        O.Expect('97412 empty first value ref get open row', 'No|97411|');
        O.Expect('97412 empty first value ref get stmt', 'err:DB:RecordNotFound|The SSX Composite does not exist. Identification fields and values: Code='''',Line=''5''');
        O.Expect('97412 comma only', 'Yes|SSX Composite: ""|SSX Composite: ""|97412');
        O.Expect('97412 comma only rec get used', 'No||');
        O.Expect('97412 comma only rec get stmt', 'err:DB:Ok|A RecordID from table ''SSX Composite'' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97412 comma only ref get unopened', 'No|0|');
        O.Expect('97412 comma only ref get open row', 'No|97411|');
        O.Expect('97412 comma only ref get stmt', 'err:DB:RecordNotFound|The SSX Composite does not exist. Identification fields and values: Code='''',Line=''0''');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_EmptyValues_B()
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, 'name empty last value', 'SSX Composite: A,');
        Ev(O, '97413 empty key', '97413: ');
        Ev(O, '97411 quoted empty', '97411: ""');
        O.Expect('name empty last value', 'Yes|SSX Composite: A|SSX Composite: A|97412');
        O.Expect('name empty last value rec get used', 'No||');
        O.Expect('name empty last value rec get stmt', 'err:DB:Ok|A RecordID from table ''SSX Composite'' cannot be used with a record from table ''SSX Row''.');
        O.Expect('name empty last value ref get unopened', 'No|0|');
        O.Expect('name empty last value ref get open row', 'No|97411|');
        O.Expect('name empty last value ref get stmt', 'err:DB:RecordNotFound|The SSX Composite does not exist. Identification fields and values: Code=''A'',Line=''0''');
        O.Expect('97413 empty key', 'Yes|SSX IntKey|SSX IntKey|97413');
        O.Expect('97413 empty key rec get used', 'No||');
        O.Expect('97413 empty key rec get stmt', 'err:DB:Ok|A RecordID from table ''SSX IntKey'' cannot be used with a record from table ''SSX Row''.');
        O.Expect('97413 empty key ref get unopened', 'No|0|');
        O.Expect('97413 empty key ref get open row', 'No|97411|');
        O.Expect('97413 empty key ref get stmt', 'err:DB:RecordNotFound|The SSX IntKey does not exist. Identification fields and values: No=''0''');
        O.Expect('97411 quoted empty', 'Yes|SSX Row: ""|SSX Row: ""|97411');
        O.Expect('97411 quoted empty rec get used', 'No||');
        O.Expect('97411 quoted empty rec get stmt', 'err:DB:RecordNotFound|The SSX Row does not exist. Identification fields and values: Code=''''');
        O.Expect('97411 quoted empty ref get unopened', 'No|0|');
        O.Expect('97411 quoted empty ref get open row', 'No|97411|');
        O.Expect('97411 quoted empty ref get stmt', 'err:DB:RecordNotFound|The SSX Row does not exist. Identification fields and values: Code=''''');
        O.Verify();
    end;

    // One text: Evaluate with the result used (result, Format(R), TableNo, Format(R, 0, 9)), on an R that holds another RecordId, as a statement, and
    // with the format numbers 1, 2 and 9.
    local procedure Forms(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        R: RecordId;
        Ok: Boolean;
        Result: Text;
    begin
        ClearLastError();
        Ok := Evaluate(R, Txt);
        Result := 'used=' + Format(Ok) + '|' + Format(R) + '|' + Format(R.TableNo()) + '|' + Format(R, 0, 9);
        if not Ok then
            Result += '|' + GetLastErrorText();
        Evaluate(R, 'SSX Row: P');
        Ok := Evaluate(R, Txt);
        Result += ' prior=' + Format(Ok) + '|' + Format(R);
        Evaluate(R, 'SSX Row: P');
        ClearLastError();
        if TryEvaluateStmt(R, Txt) then
            Result += ' stmt=ok|' + Format(R)
        else
            Result += ' stmt=err|' + Format(R) + '|' + GetLastErrorCode() + ':' + GetLastErrorText();
        Clear(R);
        Ok := Evaluate(R, Txt, 1);
        Result += ' 1=' + Format(Ok) + '|' + Format(R);
        Clear(R);
        Ok := Evaluate(R, Txt, 2);
        Result += ' 2=' + Format(Ok) + '|' + Format(R);
        Clear(R);
        Ok := Evaluate(R, Txt, 9);
        Result += ' 9=' + Format(Ok) + '|' + Format(R);
        O.Observe(Name, Result);
    end;

    [TryFunction]
    local procedure TryEvaluateStmt(var R: RecordId; Txt: Text)
    begin
        Evaluate(R, Txt);
    end;

    local procedure Tab(): Text
    var
        C: Char;
    begin
        C := 9;
        exit(Format(C));
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_Blanks_A()
    // CLAIM: what Evaluate gives for a table number that no table has, with and without blanks after the colon: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'no blank', '99999:E1');
        Forms(O, 'no blank digit', '99999:1');
        Forms(O, 'no blank quoted', '99999:"E1"');
        Forms(O, 'no blank two values', '99999:E1,2');
        Forms(O, 'no blank open quote', '99999:"E1');
        Forms(O, 'colon only', '99999:');
        O.Expect('no blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('no blank digit', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('no blank quoted', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('no blank two values', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('no blank open quote', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('colon only', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_Blanks_B()
    // CLAIM: what Evaluate gives for a table number that no table has, with and without blanks after the colon: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'two colons', '99999::');
        Forms(O, 'blank only', '99999: ');
        Forms(O, 'two blanks', '99999:  E1');
        Forms(O, 'ten blanks', '99999:          E1');
        Forms(O, 'tab', '99999:' + Tab() + 'E1');
        O.Expect('two colons', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('blank only', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('two blanks', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('ten blanks', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('tab', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_AroundNumber_A()
    // CLAIM: what Evaluate gives for a table number that no table has, with blanks and tabs around the number: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'leading blank', ' 99999: E1');
        Forms(O, 'leading blank no blank', ' 99999:E1');
        Forms(O, 'blank before colon', '99999 : E1');
        Forms(O, 'blank before colon no blank', '99999 :E1');
        Forms(O, 'number leading blank', ' 99999');
        Forms(O, 'number trailing blank', '99999 ');
        O.Expect('leading blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('leading blank no blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('blank before colon', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('blank before colon no blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('number leading blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('number trailing blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_AroundNumber_B()
    // CLAIM: what Evaluate gives for a table number that no table has, with blanks and tabs around the number: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'leading tab', Tab() + '99999: E1');
        Forms(O, 'tab before colon', '99999' + Tab() + ': E1');
        O.Expect('leading tab', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('tab before colon', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_Signs_A()
    // CLAIM: what Evaluate gives for a table number that no table has, with zeros, a sign or separators in the number: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'leading zero', '099999: E1');
        Forms(O, 'leading zero no blank', '099999:E1');
        Forms(O, 'leading zero number only', '099999');
        Forms(O, 'five zeros', '0000099999: E1');
        Forms(O, 'plus', '+99999: E1');
        Forms(O, 'plus number only', '+99999');
        O.Expect('leading zero', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('leading zero no blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('leading zero number only', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('five zeros', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('plus', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('plus number only', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_Signs_B()
    // CLAIM: what Evaluate gives for a table number that no table has, with zeros, a sign or separators in the number: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'plus blank', '+ 99999: E1');
        Forms(O, 'minus', '-99999: E1');
        Forms(O, 'decimal', '99999.0: E1');
        Forms(O, 'comma', '99,999: E1');
        Forms(O, 'exponent', '99999e0: E1');
        O.Expect('plus blank', 'used=No||0||The value "+ 99999: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "+ 99999: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('minus', 'used=No||0||The value "-99999: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "-99999: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('decimal', 'used=No||0||The value "99999.0: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "99999.0: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('comma', 'used=No||0||The value "99,999: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "99,999: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('exponent', 'used=No||0||The value "99999e0: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "99999e0: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_Wrapped_A()
    // CLAIM: what Evaluate gives for a table number that no table has, in quotes or brackets, or after the word Table: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'quoted', '"99999": E1');
        Forms(O, 'quoted no blank', '"99999":E1');
        Forms(O, 'quoted number only', '"99999"');
        Forms(O, 'brackets', '[99999]: E1');
        Forms(O, 'Table', 'Table 99999');
        Forms(O, 'Table key', 'Table 99999: E1');
        O.Expect('quoted', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('quoted no blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('quoted number only', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
#if BC28PLUS // a name in brackets without a namespace is read from BC 28
        O.Expect('brackets', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
#else
        O.Expect('brackets', 'used=No||0||The value "[99999]: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "[99999]: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
#endif
        O.Expect('Table', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('Table key', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_Wrapped_B()
    // CLAIM: what Evaluate gives for a table number that no table has, in quotes or brackets, or after the word Table: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'Table no blank', 'Table 99999:E1');
        Forms(O, 'lower case table', 'table 99999: E1');
        Forms(O, 'upper case table', 'TABLE 99999: E1');
        Forms(O, 'Table two blanks', 'Table  99999: E1');
        Forms(O, 'Table leading zero', 'Table 099999: E1');
        Forms(O, 'Table plus', 'Table +99999: E1');
        O.Expect('Table no blank', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('lower case table', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('upper case table', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('Table two blanks', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('Table leading zero', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Expect('Table plus', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_Wrapped_C()
    // CLAIM: what Evaluate gives for a table number that no table has, in quotes or brackets, or after the word Table: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'Table quoted', '"Table 99999": E1');
        Forms(O, 'Table brackets', '[Table 99999]: E1');
        Forms(O, 'Table no space', 'Table99999: E1');
        O.Expect('Table quoted', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
#if BC28PLUS // a name in brackets without a namespace is read from BC 28
        O.Expect('Table brackets', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
#else
        O.Expect('Table brackets', 'used=No||0||The value "[Table 99999]: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "[Table 99999]: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
#endif
        O.Expect('Table no space', 'used=Yes|Table 99999|99999|Table 99999 prior=Yes|Table 99999 stmt=ok|Table 99999 1=Yes|Table 99999 2=Yes|Table 99999 9=Yes|Table 99999');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_Blanks_A()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, with and without blanks after the colon: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'no blank', '97411:E1');
        Forms(O, 'no blank digit', '97411:1');
        Forms(O, 'no blank quoted', '97411:"E1"');
        Forms(O, 'no blank two values', '97411:E1,2');
        Forms(O, 'no blank open quote', '97411:"E1');
        Forms(O, 'colon only', '97411:');
        O.Expect('no blank', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('no blank digit', 'used=Yes|SSX Row: 1|97411|SSX Row: 1 prior=Yes|SSX Row: 1 stmt=ok|SSX Row: 1 1=Yes|SSX Row: 1 2=Yes|SSX Row: 1 9=Yes|SSX Row: 1');
        O.Expect('no blank quoted', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('no blank two values', 'used=No||0||The value "97411:E1,2" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "97411:E1,2" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('no blank open quote', 'used=No||0||The value "97411:"E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "97411:"E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('colon only', 'used=Yes|SSX Row|97411|SSX Row prior=Yes|SSX Row stmt=ok|SSX Row 1=Yes|SSX Row 2=Yes|SSX Row 9=Yes|SSX Row');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_Blanks_B()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, with and without blanks after the colon: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'two colons', '97411::');
        Forms(O, 'blank only', '97411: ');
        Forms(O, 'two blanks', '97411:  E1');
        Forms(O, 'ten blanks', '97411:          E1');
        Forms(O, 'tab', '97411:' + Tab() + 'E1');
        O.Expect('two colons', 'used=Yes|SSX Row: :|97411|SSX Row: : prior=Yes|SSX Row: : stmt=ok|SSX Row: : 1=Yes|SSX Row: : 2=Yes|SSX Row: : 9=Yes|SSX Row: :');
        O.Expect('blank only', 'used=Yes|SSX Row|97411|SSX Row prior=Yes|SSX Row stmt=ok|SSX Row 1=Yes|SSX Row 2=Yes|SSX Row 9=Yes|SSX Row');
        O.Expect('two blanks', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('ten blanks', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('tab', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_AroundNumber_A()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, with blanks and tabs around the number: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'leading blank', ' 97411: E1');
        Forms(O, 'leading blank no blank', ' 97411:E1');
        Forms(O, 'blank before colon', '97411 : E1');
        Forms(O, 'blank before colon no blank', '97411 :E1');
        Forms(O, 'number leading blank', ' 97411');
        Forms(O, 'number trailing blank', '97411 ');
        O.Expect('leading blank', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('leading blank no blank', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('blank before colon', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('blank before colon no blank', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('number leading blank', 'used=Yes|SSX Row|97411|SSX Row prior=Yes|SSX Row stmt=ok|SSX Row 1=Yes|SSX Row 2=Yes|SSX Row 9=Yes|SSX Row');
        O.Expect('number trailing blank', 'used=Yes|SSX Row|97411|SSX Row prior=Yes|SSX Row stmt=ok|SSX Row 1=Yes|SSX Row 2=Yes|SSX Row 9=Yes|SSX Row');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_AroundNumber_B()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, with blanks and tabs around the number: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'leading tab', Tab() + '97411: E1');
        Forms(O, 'tab before colon', '97411' + Tab() + ': E1');
        O.Expect('leading tab', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('tab before colon', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_Signs_A()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, with zeros, a sign or separators in the number: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'leading zero', '097411: E1');
        Forms(O, 'leading zero no blank', '097411:E1');
        Forms(O, 'leading zero number only', '097411');
        Forms(O, 'five zeros', '0000097411: E1');
        Forms(O, 'plus', '+97411: E1');
        Forms(O, 'plus number only', '+97411');
        O.Expect('leading zero', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('leading zero no blank', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('leading zero number only', 'used=Yes|SSX Row|97411|SSX Row prior=Yes|SSX Row stmt=ok|SSX Row 1=Yes|SSX Row 2=Yes|SSX Row 9=Yes|SSX Row');
        O.Expect('five zeros', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('plus', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('plus number only', 'used=Yes|SSX Row|97411|SSX Row prior=Yes|SSX Row stmt=ok|SSX Row 1=Yes|SSX Row 2=Yes|SSX Row 9=Yes|SSX Row');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_Signs_B()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, with zeros, a sign or separators in the number: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'plus blank', '+ 97411: E1');
        Forms(O, 'minus', '-97411: E1');
        Forms(O, 'decimal', '97411.0: E1');
        Forms(O, 'comma', '97,411: E1');
        Forms(O, 'exponent', '97411e0: E1');
        O.Expect('plus blank', 'used=No||0||The value "+ 97411: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "+ 97411: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('minus', 'used=No||0||The value "-97411: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "-97411: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('decimal', 'used=No||0||The value "97411.0: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "97411.0: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('comma', 'used=No||0||The value "97,411: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "97,411: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Expect('exponent', 'used=No||0||The value "97411e0: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "97411e0: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_Wrapped_A()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, in quotes or brackets, or after the word Table: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'quoted', '"97411": E1');
        Forms(O, 'quoted no blank', '"97411":E1');
        Forms(O, 'quoted number only', '"97411"');
        Forms(O, 'brackets', '[97411]: E1');
        Forms(O, 'Table', 'Table 97411');
        Forms(O, 'Table key', 'Table 97411: E1');
        O.Expect('quoted', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('quoted no blank', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('quoted number only', 'used=Yes|SSX Row|97411|SSX Row prior=Yes|SSX Row stmt=ok|SSX Row 1=Yes|SSX Row 2=Yes|SSX Row 9=Yes|SSX Row');
#if BC28PLUS // a name in brackets without a namespace is read from BC 28
        O.Expect('brackets', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
#else
        O.Expect('brackets', 'used=No||0||The value "[97411]: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "[97411]: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
#endif
        O.Expect('Table', 'used=Yes|SSX Row|97411|SSX Row prior=Yes|SSX Row stmt=ok|SSX Row 1=Yes|SSX Row 2=Yes|SSX Row 9=Yes|SSX Row');
        O.Expect('Table key', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_Wrapped_B()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, in quotes or brackets, or after the word Table: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'Table no blank', 'Table 97411:E1');
        Forms(O, 'lower case table', 'table 97411: E1');
        Forms(O, 'upper case table', 'TABLE 97411: E1');
        Forms(O, 'Table two blanks', 'Table  97411: E1');
        Forms(O, 'Table leading zero', 'Table 097411: E1');
        Forms(O, 'Table plus', 'Table +97411: E1');
        O.Expect('Table no blank', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('lower case table', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('upper case table', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('Table two blanks', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('Table leading zero', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Expect('Table plus', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Verify();
    end;

    [Test]
    procedure RecordId_ExistingTable_NumberForms_Wrapped_C()
    // CLAIM: what Evaluate gives for the number of a table with one Code key field, in quotes or brackets, or after the word Table: with the result used, as a statement and with the format numbers 1, 2 and 9.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Forms(O, 'Table quoted', '"Table 97411": E1');
        Forms(O, 'Table brackets', '[Table 97411]: E1');
        Forms(O, 'Table no space', 'Table97411: E1');
        O.Expect('Table quoted', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
#if BC28PLUS // a name in brackets without a namespace is read from BC 28
        O.Expect('Table brackets', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
#else
        O.Expect('Table brackets', 'used=No||0||The value "[Table 97411]: E1" can''t be evaluated into type RecordID. prior=No|SSX Row: P stmt=err|SSX Row: P|Evaluate:The value "[Table 97411]: E1" can''t be evaluated into type RecordID. 1=No| 2=No| 9=No|');
#endif
        O.Expect('Table no space', 'used=Yes|SSX Row: E1|97411|SSX Row: E1 prior=Yes|SSX Row: E1 stmt=ok|SSX Row: E1 1=Yes|SSX Row: E1 2=Yes|SSX Row: E1 9=Yes|SSX Row: E1');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_Readers()
    // CLAIM: a RecordId of a missing table answers its readers alike, whether its text had a blank after the colon, a zero or a plus before the number or not.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        Ev(O, 'no blank', '99999:E1');
        Ev(O, 'leading zero', '099999: E1');
        Ev(O, 'plus', '+99999: E1');
        Ev(O, 'blanks', ' 99999 : E1');
        O.Expect('no blank', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('no blank rec get used', 'No||');
        O.Expect('no blank rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('no blank ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('no blank ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('no blank ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('leading zero', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('leading zero rec get used', 'No||');
        O.Expect('leading zero rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('leading zero ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('leading zero ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('leading zero ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('plus', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('plus rec get used', 'No||');
        O.Expect('plus rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('plus ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('plus ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('plus ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Expect('blanks', 'Yes|Table 99999|Table 99999|99999');
        O.Expect('blanks rec get used', 'No||');
        O.Expect('blanks rec get stmt', 'err:DB:Ok|A RecordID from table '''' cannot be used with a record from table ''SSX Row''.');
        O.Expect('blanks ref get unopened', 'No|0|MetadataNotFound|<metadata object not found>');
        O.Expect('blanks ref get open row', 'No|97411|MetadataNotFound|<metadata object not found>');
        O.Expect('blanks ref get stmt', 'err:AL:MetadataNotFound|<tried to invoke missing table>');
        O.Verify();
    end;

    // The last error after one Evaluate: an older last error is raised first, or not.
    local procedure LastErr(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text; Older: Boolean; AsStatement: Boolean)
    var
        R: RecordId;
        Ok: Boolean;
    begin
        ClearLastError();
        if Older then
            asserterror Error('older');
        Ok := true;
        if AsStatement then
            Evaluate(R, Txt)
        else
            Ok := Evaluate(R, Txt);
        O.Observe(Name, Format(Ok) + '|' + Format(R) + '|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_LastError()
    // CLAIM: Evaluate of a table number that no table has answers true and still leaves a last error, whether an older last error was there or not; the number of a table leaves none.
    var
        O: Codeunit "Probe Observer";
    begin
        Setup();
        LastErr(O, 'number used', '99999', false, false);
        LastErr(O, 'number used older', '99999', true, false);
        LastErr(O, 'number stmt', '99999', false, true);
        LastErr(O, 'number stmt older', '99999', true, true);
        LastErr(O, 'key used', '99999: E1', false, false);
        LastErr(O, 'key stmt', '99999: E1', false, true);
        LastErr(O, 'no blank used', '99999:E1', false, false);
        LastErr(O, 'low number used', '1: E1', false, false);
        LastErr(O, 'system number used', '2000000999: E1', false, false);
        LastErr(O, 'minus used', '-99999: E1', false, false);
        LastErr(O, 'table used', '97411: E1', false, false);
        LastErr(O, 'table used older', '97411: E1', true, false);
        LastErr(O, 'table stmt older', '97411: E1', true, true);
        O.Expect('number used', 'Yes|Table 99999|MetadataNotFound|\      The metadata object Table 99999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('number used older', 'Yes|Table 99999|MetadataNotFound|\      The metadata object Table 99999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('number stmt', 'Yes|Table 99999|MetadataNotFound|\      The metadata object Table 99999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('number stmt older', 'Yes|Table 99999|MetadataNotFound|\      The metadata object Table 99999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('key used', 'Yes|Table 99999|MetadataNotFound|\      The metadata object Table 99999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('key stmt', 'Yes|Table 99999|MetadataNotFound|\      The metadata object Table 99999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('no blank used', 'Yes|Table 99999|MetadataNotFound|\      The metadata object Table 99999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 99999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('low number used', 'Yes|Table 1|MetadataNotFound|\      The metadata object Table 1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Table 1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('system number used', 'Yes|Table 2000000999|MetadataNotFound|\      The system metadata object Table 2000000999 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        O.Expect('minus used', 'No||Evaluate|The value "-99999: E1" can''t be evaluated into type RecordID.');
        O.Expect('table used', 'Yes|SSX Row: E1||');
        O.Expect('table used older', 'Yes|SSX Row: E1|Dialog|older');
        O.Expect('table stmt older', 'Yes|SSX Row: E1|Dialog|older');
        O.Verify();
    end;

    [Test]
    procedure RecordId_NoTable_NumberForms_LastErrorReaders()
    // CLAIM: the call stack and the GetLastErrorText(true) text of the last error that Evaluate leaves for a table number that no table has, with the result used, as a statement, in a try function and after an older error.
    var
        R: RecordId;
        Ok: Boolean;
        O: Codeunit "Probe Observer";
    begin
        Setup();
        ClearLastError();
        Ok := Evaluate(R, '99999: E1');
        ErrReaders(O, 'used', Ok);
        ClearLastError();
        Evaluate(R, '99999: E1');
        ErrReaders(O, 'stmt', true);
        ClearLastError();
        Ok := TryEvaluateStmt(R, '99999:E1');
        ErrReaders(O, 'try', Ok);
        ClearLastError();
        asserterror Error('older');
        Ok := Evaluate(R, '99999');
        ErrReaders(O, 'older', Ok);
        ClearLastError();
        Ok := Evaluate(R, '2000000999');
        ErrReaders(O, 'system number', Ok);
        O.Expect('used stack', 'Yes|');
        O.Expect('used flag', 'Yes|\      The metadata object Table 99999 was not found.\      ');
        O.Expect('stmt stack', 'Yes|');
        O.Expect('stmt flag', 'Yes|\      The metadata object Table 99999 was not found.\      ');
        O.Expect('try stack', 'Yes|');
        O.Expect('try flag', 'Yes|\      The metadata object Table 99999 was not found.\      ');
        O.Expect('older stack', 'Yes|');
        O.Expect('older flag', 'Yes|\      The metadata object Table 99999 was not found.\      ');
        O.Expect('system number stack', 'Yes|');
        O.Expect('system number flag', 'Yes|\      The system metadata object Table 2000000999 was not f');
        O.Verify();
    end;

    local procedure ErrReaders(var O: Codeunit "Probe Observer"; Name: Text; Ok: Boolean)
    begin
        O.Observe(Name + ' stack', Format(Ok) + '|' + GetLastErrorCallStack());
        O.Observe(Name + ' flag', Format(GetLastErrorText(true) = GetLastErrorText()) + '|' + CopyStr(GetLastErrorText(true), 1, 60));
    end;
}
