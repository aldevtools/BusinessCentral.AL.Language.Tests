// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-readfrom-instream-xmldocument-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 77589 "XML StreamState Bytes" (XmlStreamBytes.al).
// Probe (al-runner issue 10084, review of the runner change for 10094), written against BC 29.0, 28.5 and 27.5 (same values on all three):
//   XmlDocument.ReadFrom(InStream, Doc), without and with XmlReadOptions, over ASCII text followed by the single byte E9 (not valid
//   UTF-8) and more ASCII. The ASCII before the byte parses (text in the root, in an attribute value, a comment, CDATA, a processing
//   instruction, after an XML declaration), is complete before it, or does not parse (text before the root, a mismatched end tag,
//   two roots, an undeclared entity, a line break). Each cell records the result, the char codes of the root text or the error
//   text and code, and Position and EOS of the stream after the call; the options form records "same" when it equals the plain form.
//   Facts: the parser decodes up to the bad byte and parses that text first: a syntax error before the byte is reported, not the
//   encoding error. An E9 that the parser reaches gives "Invalid character in the given encoding" with its line and position. An E9
//   after the end of the root element is not read when nothing follows it. Position is 1 and EOS is No after every call.
// BC versions: 27, 28, 29
// local object: none (the test codeunit below).
codeunit 77591 "XML ReadFrom Ascii Before E9"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Bytes: Codeunit "XML StreamState Bytes";

    // The bytes: ASCII text, then the single byte E9 (not valid UTF-8), then more ASCII. XmlDocument.ReadFrom value form, without and
    // with XmlReadOptions. Records the result, the char codes of the root text or the error text and code, and Position and EOS.
    local procedure Cell(Name: Text; Before: Text; After: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Doc: XmlDocument;
        Root: XmlElement;
        Options: XmlReadOptions;
        Ok: Boolean;
        S: Text;
        First: Text;
        Pass: Integer;
    begin
        for Pass := 1 to 2 do begin
            Clear(TempBlob);
            Clear(Doc);
            TempBlob.CreateOutStream(OutS);
            Bytes.WriteHex(Bytes.Ascii(Before) + 'E9' + Bytes.Ascii(After), OutS);
            TempBlob.CreateInStream(InS);
            ClearLastError();
            if Pass = 1 then
                Ok := XmlDocument.ReadFrom(InS, Doc)
            else
                Ok := XmlDocument.ReadFrom(InS, Options, Doc);
            if Ok then begin
                if Doc.GetRoot(Root) then
                    S := 'ok ' + Root.Name() + '=' + Bytes.Codes(Root.InnerText())
                else
                    S := 'ok no root';
            end else
                S := 'E[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
            S += ' pos=' + Format(InS.Position()) + ' eos=' + Format(InS.EOS());
            ClearLastError();
            if Pass = 1 then begin
                First := S;
                Observer.Observe(Name, S);
            end else
                if S = First then
                    Observer.Observe(Name + ' options', 'same')
                else
                    Observer.Observe(Name + ' options', S);
        end;
    end;

    [Test]
    procedure E9_AfterParsableText()
    begin
        Cell('text in root', '<r>a', '</r>');
        Cell('text in root, no close', '<r>a', '');
        Cell('after root', '<r>a</r>', '');
        Cell('e9 in tail', '<r>a</r>', 'x');
        Observer.Expect('text in root', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('text in root options', 'same');
        Observer.Expect('text in root, no close', 'E[The following exception was encountered when processing XML data: ''Unexpected end of file has occurred. The following elements are not closed: r. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('text in root, no close options', 'same');
        Observer.Expect('after root', 'ok r=97 pos=1 eos=No');
        Observer.Expect('after root options', 'same');
        Observer.Expect('e9 in tail', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 9.'' at line 1 and position 9.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('e9 in tail options', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_InMarkup_ParsableBefore_A()
    begin
        Cell('in attribute value', '<r a="', '"/>');
        Cell('in start tag', '<r ', '="x"/>');
        Cell('in comment', '<r><!--', '--></r>');
        Cell('in cdata', '<r><![CDATA[', ']]></r>');
        Observer.Expect('in attribute value', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('in attribute value options', 'same');
        Observer.Expect('in start tag', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 4.'' at line 1 and position 4.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('in start tag options', 'same');
        Observer.Expect('in comment', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('in comment options', 'same');
        Observer.Expect('in cdata', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 13.'' at line 1 and position 13.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('in cdata options', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_InMarkup_ParsableBefore_B()
    begin
        Cell('in pi', '<r><?p ', '?></r>');
        Cell('declaration then text', '<?xml version="1.0"?><r>a', '</r>');
        Observer.Expect('in pi', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 8.'' at line 1 and position 8.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('in pi options', 'same');
        Observer.Expect('declaration then text', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 26.'' at line 1 and position 26.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('declaration then text options', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_RootLevel_BrokenBefore_A()
    begin
        Cell('text then tag', 'x<r>', '</r>');
        Cell('text only', 'x', '');
        Cell('e9 first', '', '<r/>');
        Cell('lt then e9', '<', '/>');
        Observer.Expect('text then tag', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('text then tag options', 'same');
        Observer.Expect('text only', 'E[The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('text only options', 'same');
        Observer.Expect('e9 first', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 1.'' at line 1 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('e9 first options', 'same');
        Observer.Expect('lt then e9', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 2.'' at line 1 and position 2.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('lt then e9 options', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_RootLevel_BrokenBefore_B()
    begin
        Cell('lt e9 in r', '<r><', '/r>');
        Cell('amp then e9', '<r>a&', ';</r>');
        Observer.Expect('lt e9 in r', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('lt e9 in r options', 'same');
        Observer.Expect('amp then e9', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('amp then e9 options', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_InsideRoot_BrokenBefore_A()
    var
        Lf: Text[1];
        Cr: Text[1];
    begin
        Lf[1] := 10;
        Cr[1] := 13;
        Cell('mismatched close', '<r>a</s>', 'x');
        Cell('two roots', '<r/><s/>', '');
        Cell('lf before e9', '<r>a' + Lf, '</r>');
        Cell('crlf before e9', '<r>a' + Cr + Lf, '</r>');
        Observer.Expect('mismatched close', 'E[The following exception was encountered when processing XML data: ''The ''r'' start tag on line 1 position 2 does not match the end tag of ''s''. Line 1, position 7.'' at line 1 and position 7.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('mismatched close options', 'same');
        Observer.Expect('two roots', 'E[The following exception was encountered when processing XML data: ''There are multiple root elements. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('two roots options', 'same');
        Observer.Expect('lf before e9', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('lf before e9 options', 'same');
        Observer.Expect('crlf before e9', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 2, position 1.'' at line 2 and position 1.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('crlf before e9 options', 'same');
        Observer.Verify();
    end;

    [Test]
    procedure E9_InsideRoot_BrokenBefore_B()
    var
        Lf: Text[1];
        Cr: Text[1];
    begin
        Lf[1] := 10;
        Cr[1] := 13;
        Cell('bad entity', '<r>&bad;', '</r>');
        Cell('unclosed start', '<r><a', '</r>');
        Observer.Expect('bad entity', 'E[The following exception was encountered when processing XML data: ''Reference to undeclared entity ''bad''. Line 1, position 5.'' at line 1 and position 5.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('bad entity options', 'same');
        Observer.Expect('unclosed start', 'E[The following exception was encountered when processing XML data: ''Invalid character in the given encoding. Line 1, position 6.'' at line 1 and position 6.|Xml:Xml] pos=1 eos=No');
        Observer.Expect('unclosed start options', 'same');
        Observer.Verify();
    end;
}
