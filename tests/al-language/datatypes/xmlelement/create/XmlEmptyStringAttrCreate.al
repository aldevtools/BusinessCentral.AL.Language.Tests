// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (a standalone app first, then this file).
// Facts (the three BC versions gave the same value for every cell):
// 1. AddFirst and AddAfterSelf of an XmlAttribute raise NavNCLArgumentException as a statement and answer false with the return value used, and add nothing,
//    in every cell measured here, whatever empty strings stand beside the attribute. No cell passes another non-empty argument (for example text 'x' or an
//    element), so this file does not show that the empty strings matter; every cell raises or answers false, form 1 (the attribute alone) too. The forms
//    are: the attribute alone (1), with one empty string before or after it (e, r), and for the states N, E, ATX, ATE, CM, CD, EL and ATPI also between two,
//    after two, before two and among four (g, h, i, j). The states AT, X, PI, ATEL, ATCM and ATCD have the forms 1, e and r only; the AddAfterSelf states with
//    siblings (SIB, SIBAT, SIBX) have the forms 1, e and r only and no AddFirst cell. The element may have no child, a given empty string, an attribute, text,
//    element, comment, CDATA or processing instruction children, or an attribute and one of them (the states listed above); for AddAfterSelf it stands
//    alone in its parent or has siblings on both sides.
// 2. XmlElement.Create(Name, Node, ...) takes the node as content, not as a namespace, for an XmlText, XmlElement, XmlComment, XmlCData and
//    XmlProcessingInstruction variable and for an XmlNode variable that holds an element. An XmlAttribute variable becomes an attribute of the new element
//    (cell At.-: <n k="v" />, no child, IsEmpty Yes). After it, nothing, an empty string, a text, an XmlElement or an XmlText follow (also two texts).
//    A text after an XmlText variable is appended to that node: the variable holds the longer text afterwards, and the element holds that one node.
//    An empty XmlNodeList adds nothing (cells Nl.*). With a namespace as the second argument and the node as the third the node is content (cells ns.*);
//    with the node second, a namespace third and a text fourth the strings are appended as text (cells ns2.*, for example <n>turn:xy</n>).
// Related on master (not rewritten here): PnAXmlEmptyTextContent.al pins Create('P', XmlText, ''), Create('P', Attr, '') and Create('P', Attr) (c17, c18, c20);
//    XmlElement.al (near line 384) pins an asserterror AddFirst(attribute) on an element with an attribute and children. The cells Tx.e, At.e, At.- and the
//    AT and ATEL f1 cells here repeat those shapes with other arguments or states.
// CLAIM: In the cells measured here, AddFirst and AddAfterSelf with an XmlAttribute argument raise NavNCLArgumentException as a statement and answer false with the return value used and add nothing, whatever empty strings stand beside it (no cell has another non-empty argument); XmlElement.Create(Name, Node, ...) takes an XmlText, XmlElement, XmlComment, XmlCData, XmlProcessingInstruction or element XmlNode as content and an XmlAttribute as an attribute.
// BC versions: 27, 28, 29
//
// Cell: <state>.<operation> for the attribute cells, <node kind>.<third argument> for the Create cells. A value is <result>|<child count>|<child node types
// E element, T text, D CDATA, C comment, P processing instruction>|[<WriteTo of the element, or R=<WriteTo of the parent R> for AddAfterSelf>]. A result is ok,
// ERR <error text> or ret=<value> where the call was written with its return value used. A Create cell has IsEmpty and the value of the XmlText variable (tx=) too.
// States: N Create(a); E Add(''); AT an attribute k; ATX Create(a, '', attribute, 'x'); ATE Create(a, '', attribute, ''); X text 'x'; EL element child; ATEL attribute and element;
// CM, CD, PI a comment, CDATA or processing instruction child; ATCM, ATCD, ATPI the same with an attribute; SIB, SIBAT, SIBX the element between the siblings s1 and s2 (no content, an attribute, text).
// Operations: f / a for AddFirst / AddAfterSelf, then 1 attribute, e attribute and '', r '' and attribute, g attribute and two '', h two '' and attribute, i '', attribute, '', j four '' and attribute; S statement, R result used.

codeunit 72397 "LT Xml AttrEmptyStr Cells"
{
    var
        P: XmlElement;
        R: XmlElement;
        HasR: Boolean;
        A2: XmlAttribute;

    procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; StateId: Text; Op: Text)
    var
        Ret: Text;
    begin
        Build(StateId);
        A2 := XmlAttribute.Create('k2', 'v2');
        HasR := Op[1] = 'a';
        if HasR then begin
            R := XmlElement.Create('R');
            R.Add(P);
            if StateId.StartsWith('SIB') then begin
                R.AddFirst(XmlElement.Create('s1'));
                R.Add(XmlElement.Create('s2'));
            end;
        end;
        Ret := 'ok';
        if not Apply(Op, Ret) then
            Ret := 'ERR ' + GetLastErrorText();
        Observer.Observe(Name, Ret + '|' + State());
    end;

    local procedure Build(StateId: Text)
    var
        Ab: XmlAttribute;
    begin
        Ab := XmlAttribute.Create('k', 'v');
        P := XmlElement.Create('a');
        if StateId = 'SIBAT' then
            P.Add(Ab);
        if StateId = 'SIBX' then
            P.Add('x');
        case StateId of
            'E':
                P.Add('');
            'AT':
                P.Add(Ab);
            'ATX':
                P := XmlElement.Create('a', '', Ab, 'x');
            'ATE':
                P := XmlElement.Create('a', '', Ab, '');
            'X':
                P.Add('x');
            'EL':
                P.Add(XmlElement.Create('c'));
            'ATEL':
                begin
                    P.Add(Ab);
                    P.Add(XmlElement.Create('c'));
                end;
            'CM':
                P.Add(XmlComment.Create('cm'));
            'CD':
                P.Add(XmlCData.Create('cd'));
            'PI':
                P.Add(XmlProcessingInstruction.Create('pi', 'data'));
            'ATCM':
                begin
                    P.Add(Ab);
                    P.Add(XmlComment.Create('cm'));
                end;
            'ATCD':
                begin
                    P.Add(Ab);
                    P.Add(XmlCData.Create('cd'));
                end;
            'ATPI':
                begin
                    P.Add(Ab);
                    P.Add(XmlProcessingInstruction.Create('pi', 'data'));
                end;
        end;
    end;

    [TryFunction]
    local procedure Apply(Op: Text; var Ret: Text)
    var
        Ok: Boolean;
    begin
        case Op of
            'f1S':
                P.AddFirst(A2);
            'f1R':
                begin
                    Ok := P.AddFirst(A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'feS':
                P.AddFirst(A2, '');
            'feR':
                begin
                    Ok := P.AddFirst(A2, '');
                    Ret := 'ret=' + Format(Ok);
                end;
            'frS':
                P.AddFirst('', A2);
            'frR':
                begin
                    Ok := P.AddFirst('', A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'a1S':
                P.AddAfterSelf(A2);
            'a1R':
                begin
                    Ok := P.AddAfterSelf(A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'aeS':
                P.AddAfterSelf(A2, '');
            'aeR':
                begin
                    Ok := P.AddAfterSelf(A2, '');
                    Ret := 'ret=' + Format(Ok);
                end;
            'arS':
                P.AddAfterSelf('', A2);
            'arR':
                begin
                    Ok := P.AddAfterSelf('', A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'fgS':
                P.AddFirst(A2, '', '');
            'fgR':
                begin
                    Ok := P.AddFirst(A2, '', '');
                    Ret := 'ret=' + Format(Ok);
                end;
            'fhS':
                P.AddFirst('', '', A2);
            'fhR':
                begin
                    Ok := P.AddFirst('', '', A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'fiS':
                P.AddFirst('', A2, '');
            'fiR':
                begin
                    Ok := P.AddFirst('', A2, '');
                    Ret := 'ret=' + Format(Ok);
                end;
            'fjS':
                P.AddFirst('', '', '', '', A2);
            'fjR':
                begin
                    Ok := P.AddFirst('', '', '', '', A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'agS':
                P.AddAfterSelf(A2, '', '');
            'agR':
                begin
                    Ok := P.AddAfterSelf(A2, '', '');
                    Ret := 'ret=' + Format(Ok);
                end;
            'ahS':
                P.AddAfterSelf('', '', A2);
            'ahR':
                begin
                    Ok := P.AddAfterSelf('', '', A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'aiS':
                P.AddAfterSelf('', A2, '');
            'aiR':
                begin
                    Ok := P.AddAfterSelf('', A2, '');
                    Ret := 'ret=' + Format(Ok);
                end;
            'ajS':
                P.AddAfterSelf('', '', '', '', A2);
            'ajR':
                begin
                    Ok := P.AddAfterSelf('', '', '', '', A2);
                    Ret := 'ret=' + Format(Ok);
                end;
        end;
    end;

    local procedure State(): Text
    var
        T: Text;
        TR: Text;
        N: XmlNode;
        Types: Text;
        Result: Text;
    begin
        P.WriteTo(T);
        foreach N in P.GetChildNodes() do
            if N.IsXmlElement() then
                Types += 'E'
            else
                if N.IsXmlText() then
                    Types += 'T'
                else
                    if N.IsXmlCData() then
                        Types += 'D'
                    else
                        if N.IsXmlComment() then
                            Types += 'C'
                        else
                            if N.IsXmlProcessingInstruction() then
                                Types += 'P'
                            else
                                Types += '?';
        Result := Format(P.GetChildNodes().Count()) + '|' + Types;
        if not HasR then
            Result += '|' + T;
        if HasR then begin
            R.WriteTo(TR);
            Result += '|R=' + TR;
        end;
        exit(Result);
    end;
}

codeunit 72396 "LT Xml AttrEmptyStr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT Xml AttrEmptyStr Cells";

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_01()
    begin
        Cells.Cell(Observer, 'N.f1S', 'N', 'f1S');
        Cells.Cell(Observer, 'N.f1R', 'N', 'f1R');
        Cells.Cell(Observer, 'N.feS', 'N', 'feS');
        Cells.Cell(Observer, 'N.feR', 'N', 'feR');
        Cells.Cell(Observer, 'N.frS', 'N', 'frS');
        Cells.Cell(Observer, 'N.frR', 'N', 'frR');
        Observer.Expect('N.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a />');
        Observer.Expect('N.f1R', 'ret=No|0||<a />');
        Observer.Expect('N.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a />');
        Observer.Expect('N.feR', 'ret=No|0||<a />');
        Observer.Expect('N.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a />');
        Observer.Expect('N.frR', 'ret=No|0||<a />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_02()
    begin
        Cells.Cell(Observer, 'E.f1S', 'E', 'f1S');
        Cells.Cell(Observer, 'E.f1R', 'E', 'f1R');
        Cells.Cell(Observer, 'E.feS', 'E', 'feS');
        Cells.Cell(Observer, 'E.feR', 'E', 'feR');
        Cells.Cell(Observer, 'E.frS', 'E', 'frS');
        Cells.Cell(Observer, 'E.frR', 'E', 'frR');
        Observer.Expect('E.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a></a>');
        Observer.Expect('E.f1R', 'ret=No|0||<a></a>');
        Observer.Expect('E.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a></a>');
        Observer.Expect('E.feR', 'ret=No|0||<a></a>');
        Observer.Expect('E.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a></a>');
        Observer.Expect('E.frR', 'ret=No|0||<a></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_03()
    begin
        Cells.Cell(Observer, 'AT.f1S', 'AT', 'f1S');
        Cells.Cell(Observer, 'AT.f1R', 'AT', 'f1R');
        Cells.Cell(Observer, 'AT.feS', 'AT', 'feS');
        Cells.Cell(Observer, 'AT.feR', 'AT', 'feR');
        Cells.Cell(Observer, 'AT.frS', 'AT', 'frS');
        Cells.Cell(Observer, 'AT.frR', 'AT', 'frR');
        Observer.Expect('AT.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v" />');
        Observer.Expect('AT.f1R', 'ret=No|0||<a k="v" />');
        Observer.Expect('AT.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v" />');
        Observer.Expect('AT.feR', 'ret=No|0||<a k="v" />');
        Observer.Expect('AT.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v" />');
        Observer.Expect('AT.frR', 'ret=No|0||<a k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_04()
    begin
        Cells.Cell(Observer, 'ATX.f1S', 'ATX', 'f1S');
        Cells.Cell(Observer, 'ATX.f1R', 'ATX', 'f1R');
        Cells.Cell(Observer, 'ATX.feS', 'ATX', 'feS');
        Cells.Cell(Observer, 'ATX.feR', 'ATX', 'feR');
        Cells.Cell(Observer, 'ATX.frS', 'ATX', 'frS');
        Cells.Cell(Observer, 'ATX.frR', 'ATX', 'frR');
        Observer.Expect('ATX.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.f1R', 'ret=No|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.feR', 'ret=No|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.frR', 'ret=No|1|T|<a k="v">x</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_05()
    begin
        Cells.Cell(Observer, 'ATE.f1S', 'ATE', 'f1S');
        Cells.Cell(Observer, 'ATE.f1R', 'ATE', 'f1R');
        Cells.Cell(Observer, 'ATE.feS', 'ATE', 'feS');
        Cells.Cell(Observer, 'ATE.feR', 'ATE', 'feR');
        Cells.Cell(Observer, 'ATE.frS', 'ATE', 'frS');
        Cells.Cell(Observer, 'ATE.frR', 'ATE', 'frR');
        Observer.Expect('ATE.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v"></a>');
        Observer.Expect('ATE.f1R', 'ret=No|0||<a k="v"></a>');
        Observer.Expect('ATE.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v"></a>');
        Observer.Expect('ATE.feR', 'ret=No|0||<a k="v"></a>');
        Observer.Expect('ATE.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v"></a>');
        Observer.Expect('ATE.frR', 'ret=No|0||<a k="v"></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_06()
    begin
        Cells.Cell(Observer, 'X.f1S', 'X', 'f1S');
        Cells.Cell(Observer, 'X.f1R', 'X', 'f1R');
        Cells.Cell(Observer, 'X.feS', 'X', 'feS');
        Cells.Cell(Observer, 'X.feR', 'X', 'feR');
        Cells.Cell(Observer, 'X.frS', 'X', 'frS');
        Cells.Cell(Observer, 'X.frR', 'X', 'frR');
        Observer.Expect('X.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a>x</a>');
        Observer.Expect('X.f1R', 'ret=No|1|T|<a>x</a>');
        Observer.Expect('X.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a>x</a>');
        Observer.Expect('X.feR', 'ret=No|1|T|<a>x</a>');
        Observer.Expect('X.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a>x</a>');
        Observer.Expect('X.frR', 'ret=No|1|T|<a>x</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_07()
    begin
        Cells.Cell(Observer, 'EL.f1S', 'EL', 'f1S');
        Cells.Cell(Observer, 'EL.f1R', 'EL', 'f1R');
        Cells.Cell(Observer, 'EL.feS', 'EL', 'feS');
        Cells.Cell(Observer, 'EL.feR', 'EL', 'feR');
        Cells.Cell(Observer, 'EL.frS', 'EL', 'frS');
        Cells.Cell(Observer, 'EL.frR', 'EL', 'frR');
        Observer.Expect('EL.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.f1R', 'ret=No|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.feR', 'ret=No|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.frR', 'ret=No|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_08()
    begin
        Cells.Cell(Observer, 'ATEL.f1S', 'ATEL', 'f1S');
        Cells.Cell(Observer, 'ATEL.f1R', 'ATEL', 'f1R');
        Cells.Cell(Observer, 'ATEL.feS', 'ATEL', 'feS');
        Cells.Cell(Observer, 'ATEL.feR', 'ATEL', 'feR');
        Cells.Cell(Observer, 'ATEL.frS', 'ATEL', 'frS');
        Cells.Cell(Observer, 'ATEL.frR', 'ATEL', 'frR');
        Observer.Expect('ATEL.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a k="v">\r\n  <c />\r\n</a>');
        Observer.Expect('ATEL.f1R', 'ret=No|1|E|<a k="v">\r\n  <c />\r\n</a>');
        Observer.Expect('ATEL.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a k="v">\r\n  <c />\r\n</a>');
        Observer.Expect('ATEL.feR', 'ret=No|1|E|<a k="v">\r\n  <c />\r\n</a>');
        Observer.Expect('ATEL.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a k="v">\r\n  <c />\r\n</a>');
        Observer.Expect('ATEL.frR', 'ret=No|1|E|<a k="v">\r\n  <c />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_09()
    begin
        Cells.Cell(Observer, 'CM.f1S', 'CM', 'f1S');
        Cells.Cell(Observer, 'CM.f1R', 'CM', 'f1R');
        Cells.Cell(Observer, 'CM.feS', 'CM', 'feS');
        Cells.Cell(Observer, 'CM.feR', 'CM', 'feR');
        Cells.Cell(Observer, 'CM.frS', 'CM', 'frS');
        Cells.Cell(Observer, 'CM.frR', 'CM', 'frR');
        Observer.Expect('CM.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.f1R', 'ret=No|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.feR', 'ret=No|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.frR', 'ret=No|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_10()
    begin
        Cells.Cell(Observer, 'CD.f1S', 'CD', 'f1S');
        Cells.Cell(Observer, 'CD.f1R', 'CD', 'f1R');
        Cells.Cell(Observer, 'CD.feS', 'CD', 'feS');
        Cells.Cell(Observer, 'CD.feR', 'CD', 'feR');
        Cells.Cell(Observer, 'CD.frS', 'CD', 'frS');
        Cells.Cell(Observer, 'CD.frR', 'CD', 'frR');
        Observer.Expect('CD.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.f1R', 'ret=No|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.feR', 'ret=No|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.frR', 'ret=No|1|D|<a><![CDATA[cd]]></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_11()
    begin
        Cells.Cell(Observer, 'PI.f1S', 'PI', 'f1S');
        Cells.Cell(Observer, 'PI.f1R', 'PI', 'f1R');
        Cells.Cell(Observer, 'PI.feS', 'PI', 'feS');
        Cells.Cell(Observer, 'PI.feR', 'PI', 'feR');
        Cells.Cell(Observer, 'PI.frS', 'PI', 'frS');
        Cells.Cell(Observer, 'PI.frR', 'PI', 'frR');
        Observer.Expect('PI.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a>\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('PI.f1R', 'ret=No|1|P|<a>\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('PI.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a>\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('PI.feR', 'ret=No|1|P|<a>\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('PI.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a>\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('PI.frR', 'ret=No|1|P|<a>\r\n  <?pi data?>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_12()
    begin
        Cells.Cell(Observer, 'ATCM.f1S', 'ATCM', 'f1S');
        Cells.Cell(Observer, 'ATCM.f1R', 'ATCM', 'f1R');
        Cells.Cell(Observer, 'ATCM.feS', 'ATCM', 'feS');
        Cells.Cell(Observer, 'ATCM.feR', 'ATCM', 'feR');
        Cells.Cell(Observer, 'ATCM.frS', 'ATCM', 'frS');
        Cells.Cell(Observer, 'ATCM.frR', 'ATCM', 'frR');
        Observer.Expect('ATCM.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a k="v">\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('ATCM.f1R', 'ret=No|1|C|<a k="v">\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('ATCM.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a k="v">\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('ATCM.feR', 'ret=No|1|C|<a k="v">\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('ATCM.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a k="v">\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('ATCM.frR', 'ret=No|1|C|<a k="v">\r\n  <!--cm-->\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_13()
    begin
        Cells.Cell(Observer, 'ATCD.f1S', 'ATCD', 'f1S');
        Cells.Cell(Observer, 'ATCD.f1R', 'ATCD', 'f1R');
        Cells.Cell(Observer, 'ATCD.feS', 'ATCD', 'feS');
        Cells.Cell(Observer, 'ATCD.feR', 'ATCD', 'feR');
        Cells.Cell(Observer, 'ATCD.frS', 'ATCD', 'frS');
        Cells.Cell(Observer, 'ATCD.frR', 'ATCD', 'frR');
        Observer.Expect('ATCD.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a k="v"><![CDATA[cd]]></a>');
        Observer.Expect('ATCD.f1R', 'ret=No|1|D|<a k="v"><![CDATA[cd]]></a>');
        Observer.Expect('ATCD.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a k="v"><![CDATA[cd]]></a>');
        Observer.Expect('ATCD.feR', 'ret=No|1|D|<a k="v"><![CDATA[cd]]></a>');
        Observer.Expect('ATCD.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a k="v"><![CDATA[cd]]></a>');
        Observer.Expect('ATCD.frR', 'ret=No|1|D|<a k="v"><![CDATA[cd]]></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddFirstAttributeNextToEmptyString_14()
    begin
        Cells.Cell(Observer, 'ATPI.f1S', 'ATPI', 'f1S');
        Cells.Cell(Observer, 'ATPI.f1R', 'ATPI', 'f1R');
        Cells.Cell(Observer, 'ATPI.feS', 'ATPI', 'feS');
        Cells.Cell(Observer, 'ATPI.feR', 'ATPI', 'feR');
        Cells.Cell(Observer, 'ATPI.frS', 'ATPI', 'frS');
        Cells.Cell(Observer, 'ATPI.frR', 'ATPI', 'frR');
        Observer.Expect('ATPI.f1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.f1R', 'ret=No|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.feS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.feR', 'ret=No|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.frS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.frR', 'ret=No|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_01()
    begin
        Cells.Cell(Observer, 'N.a1S', 'N', 'a1S');
        Cells.Cell(Observer, 'N.a1R', 'N', 'a1R');
        Cells.Cell(Observer, 'N.aeS', 'N', 'aeS');
        Cells.Cell(Observer, 'N.aeR', 'N', 'aeR');
        Cells.Cell(Observer, 'N.arS', 'N', 'arS');
        Cells.Cell(Observer, 'N.arR', 'N', 'arR');
        Observer.Expect('N.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.a1R', 'ret=No|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.aeR', 'ret=No|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.arR', 'ret=No|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_02()
    begin
        Cells.Cell(Observer, 'E.a1S', 'E', 'a1S');
        Cells.Cell(Observer, 'E.a1R', 'E', 'a1R');
        Cells.Cell(Observer, 'E.aeS', 'E', 'aeS');
        Cells.Cell(Observer, 'E.aeR', 'E', 'aeR');
        Cells.Cell(Observer, 'E.arS', 'E', 'arS');
        Cells.Cell(Observer, 'E.arR', 'E', 'arR');
        Observer.Expect('E.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.a1R', 'ret=No|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.aeR', 'ret=No|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.arR', 'ret=No|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_03()
    begin
        Cells.Cell(Observer, 'AT.a1S', 'AT', 'a1S');
        Cells.Cell(Observer, 'AT.a1R', 'AT', 'a1R');
        Cells.Cell(Observer, 'AT.aeS', 'AT', 'aeS');
        Cells.Cell(Observer, 'AT.aeR', 'AT', 'aeR');
        Cells.Cell(Observer, 'AT.arS', 'AT', 'arS');
        Cells.Cell(Observer, 'AT.arR', 'AT', 'arR');
        Observer.Expect('AT.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Expect('AT.a1R', 'ret=No|0||R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Expect('AT.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Expect('AT.aeR', 'ret=No|0||R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Expect('AT.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Expect('AT.arR', 'ret=No|0||R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_04()
    begin
        Cells.Cell(Observer, 'ATX.a1S', 'ATX', 'a1S');
        Cells.Cell(Observer, 'ATX.a1R', 'ATX', 'a1R');
        Cells.Cell(Observer, 'ATX.aeS', 'ATX', 'aeS');
        Cells.Cell(Observer, 'ATX.aeR', 'ATX', 'aeR');
        Cells.Cell(Observer, 'ATX.arS', 'ATX', 'arS');
        Cells.Cell(Observer, 'ATX.arR', 'ATX', 'arR');
        Observer.Expect('ATX.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.a1R', 'ret=No|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.aeR', 'ret=No|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.arR', 'ret=No|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_05()
    begin
        Cells.Cell(Observer, 'ATE.a1S', 'ATE', 'a1S');
        Cells.Cell(Observer, 'ATE.a1R', 'ATE', 'a1R');
        Cells.Cell(Observer, 'ATE.aeS', 'ATE', 'aeS');
        Cells.Cell(Observer, 'ATE.aeR', 'ATE', 'aeR');
        Cells.Cell(Observer, 'ATE.arS', 'ATE', 'arS');
        Cells.Cell(Observer, 'ATE.arR', 'ATE', 'arR');
        Observer.Expect('ATE.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.a1R', 'ret=No|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.aeR', 'ret=No|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.arR', 'ret=No|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_06()
    begin
        Cells.Cell(Observer, 'X.a1S', 'X', 'a1S');
        Cells.Cell(Observer, 'X.a1R', 'X', 'a1R');
        Cells.Cell(Observer, 'X.aeS', 'X', 'aeS');
        Cells.Cell(Observer, 'X.aeR', 'X', 'aeR');
        Cells.Cell(Observer, 'X.arS', 'X', 'arS');
        Cells.Cell(Observer, 'X.arR', 'X', 'arR');
        Observer.Expect('X.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a>x</a>\r\n</R>');
        Observer.Expect('X.a1R', 'ret=No|1|T|R=<R>\r\n  <a>x</a>\r\n</R>');
        Observer.Expect('X.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a>x</a>\r\n</R>');
        Observer.Expect('X.aeR', 'ret=No|1|T|R=<R>\r\n  <a>x</a>\r\n</R>');
        Observer.Expect('X.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a>x</a>\r\n</R>');
        Observer.Expect('X.arR', 'ret=No|1|T|R=<R>\r\n  <a>x</a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_07()
    begin
        Cells.Cell(Observer, 'EL.a1S', 'EL', 'a1S');
        Cells.Cell(Observer, 'EL.a1R', 'EL', 'a1R');
        Cells.Cell(Observer, 'EL.aeS', 'EL', 'aeS');
        Cells.Cell(Observer, 'EL.aeR', 'EL', 'aeR');
        Cells.Cell(Observer, 'EL.arS', 'EL', 'arS');
        Cells.Cell(Observer, 'EL.arR', 'EL', 'arR');
        Observer.Expect('EL.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.a1R', 'ret=No|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.aeR', 'ret=No|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.arR', 'ret=No|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_08()
    begin
        Cells.Cell(Observer, 'ATEL.a1S', 'ATEL', 'a1S');
        Cells.Cell(Observer, 'ATEL.a1R', 'ATEL', 'a1R');
        Cells.Cell(Observer, 'ATEL.aeS', 'ATEL', 'aeS');
        Cells.Cell(Observer, 'ATEL.aeR', 'ATEL', 'aeR');
        Cells.Cell(Observer, 'ATEL.arS', 'ATEL', 'arS');
        Cells.Cell(Observer, 'ATEL.arR', 'ATEL', 'arR');
        Observer.Expect('ATEL.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a k="v">\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('ATEL.a1R', 'ret=No|1|E|R=<R>\r\n  <a k="v">\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('ATEL.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a k="v">\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('ATEL.aeR', 'ret=No|1|E|R=<R>\r\n  <a k="v">\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('ATEL.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a k="v">\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('ATEL.arR', 'ret=No|1|E|R=<R>\r\n  <a k="v">\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_09()
    begin
        Cells.Cell(Observer, 'CM.a1S', 'CM', 'a1S');
        Cells.Cell(Observer, 'CM.a1R', 'CM', 'a1R');
        Cells.Cell(Observer, 'CM.aeS', 'CM', 'aeS');
        Cells.Cell(Observer, 'CM.aeR', 'CM', 'aeR');
        Cells.Cell(Observer, 'CM.arS', 'CM', 'arS');
        Cells.Cell(Observer, 'CM.arR', 'CM', 'arR');
        Observer.Expect('CM.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.a1R', 'ret=No|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.aeR', 'ret=No|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.arR', 'ret=No|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_10()
    begin
        Cells.Cell(Observer, 'CD.a1S', 'CD', 'a1S');
        Cells.Cell(Observer, 'CD.a1R', 'CD', 'a1R');
        Cells.Cell(Observer, 'CD.aeS', 'CD', 'aeS');
        Cells.Cell(Observer, 'CD.aeR', 'CD', 'aeR');
        Cells.Cell(Observer, 'CD.arS', 'CD', 'arS');
        Cells.Cell(Observer, 'CD.arR', 'CD', 'arR');
        Observer.Expect('CD.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.a1R', 'ret=No|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.aeR', 'ret=No|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.arR', 'ret=No|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_11()
    begin
        Cells.Cell(Observer, 'PI.a1S', 'PI', 'a1S');
        Cells.Cell(Observer, 'PI.a1R', 'PI', 'a1R');
        Cells.Cell(Observer, 'PI.aeS', 'PI', 'aeS');
        Cells.Cell(Observer, 'PI.aeR', 'PI', 'aeR');
        Cells.Cell(Observer, 'PI.arS', 'PI', 'arS');
        Cells.Cell(Observer, 'PI.arR', 'PI', 'arR');
        Observer.Expect('PI.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a>\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('PI.a1R', 'ret=No|1|P|R=<R>\r\n  <a>\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('PI.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a>\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('PI.aeR', 'ret=No|1|P|R=<R>\r\n  <a>\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('PI.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a>\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('PI.arR', 'ret=No|1|P|R=<R>\r\n  <a>\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_12()
    begin
        Cells.Cell(Observer, 'ATCM.a1S', 'ATCM', 'a1S');
        Cells.Cell(Observer, 'ATCM.a1R', 'ATCM', 'a1R');
        Cells.Cell(Observer, 'ATCM.aeS', 'ATCM', 'aeS');
        Cells.Cell(Observer, 'ATCM.aeR', 'ATCM', 'aeR');
        Cells.Cell(Observer, 'ATCM.arS', 'ATCM', 'arS');
        Cells.Cell(Observer, 'ATCM.arR', 'ATCM', 'arR');
        Observer.Expect('ATCM.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a k="v">\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('ATCM.a1R', 'ret=No|1|C|R=<R>\r\n  <a k="v">\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('ATCM.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a k="v">\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('ATCM.aeR', 'ret=No|1|C|R=<R>\r\n  <a k="v">\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('ATCM.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a k="v">\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('ATCM.arR', 'ret=No|1|C|R=<R>\r\n  <a k="v">\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_13()
    begin
        Cells.Cell(Observer, 'ATCD.a1S', 'ATCD', 'a1S');
        Cells.Cell(Observer, 'ATCD.a1R', 'ATCD', 'a1R');
        Cells.Cell(Observer, 'ATCD.aeS', 'ATCD', 'aeS');
        Cells.Cell(Observer, 'ATCD.aeR', 'ATCD', 'aeR');
        Cells.Cell(Observer, 'ATCD.arS', 'ATCD', 'arS');
        Cells.Cell(Observer, 'ATCD.arR', 'ATCD', 'arR');
        Observer.Expect('ATCD.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a k="v"><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('ATCD.a1R', 'ret=No|1|D|R=<R>\r\n  <a k="v"><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('ATCD.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a k="v"><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('ATCD.aeR', 'ret=No|1|D|R=<R>\r\n  <a k="v"><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('ATCD.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a k="v"><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('ATCD.arR', 'ret=No|1|D|R=<R>\r\n  <a k="v"><![CDATA[cd]]></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAfterSelfAttributeNextToEmptyString_14()
    begin
        Cells.Cell(Observer, 'ATPI.a1S', 'ATPI', 'a1S');
        Cells.Cell(Observer, 'ATPI.a1R', 'ATPI', 'a1R');
        Cells.Cell(Observer, 'ATPI.aeS', 'ATPI', 'aeS');
        Cells.Cell(Observer, 'ATPI.aeR', 'ATPI', 'aeR');
        Cells.Cell(Observer, 'ATPI.arS', 'ATPI', 'arS');
        Cells.Cell(Observer, 'ATPI.arR', 'ATPI', 'arR');
        Observer.Expect('ATPI.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.a1R', 'ret=No|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.aeR', 'ret=No|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.arR', 'ret=No|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_01()
    begin
        Cells.Cell(Observer, 'N.fgS', 'N', 'fgS');
        Cells.Cell(Observer, 'N.fgR', 'N', 'fgR');
        Cells.Cell(Observer, 'N.fhS', 'N', 'fhS');
        Cells.Cell(Observer, 'N.fhR', 'N', 'fhR');
        Cells.Cell(Observer, 'N.fiS', 'N', 'fiS');
        Cells.Cell(Observer, 'N.fiR', 'N', 'fiR');
        Observer.Expect('N.fgS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a />');
        Observer.Expect('N.fgR', 'ret=No|0||<a />');
        Observer.Expect('N.fhS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a />');
        Observer.Expect('N.fhR', 'ret=No|0||<a />');
        Observer.Expect('N.fiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a />');
        Observer.Expect('N.fiR', 'ret=No|0||<a />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_02()
    begin
        Cells.Cell(Observer, 'N.fjS', 'N', 'fjS');
        Cells.Cell(Observer, 'N.fjR', 'N', 'fjR');
        Cells.Cell(Observer, 'N.agS', 'N', 'agS');
        Cells.Cell(Observer, 'N.agR', 'N', 'agR');
        Cells.Cell(Observer, 'N.ahS', 'N', 'ahS');
        Cells.Cell(Observer, 'N.ahR', 'N', 'ahR');
        Observer.Expect('N.fjS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a />');
        Observer.Expect('N.fjR', 'ret=No|0||<a />');
        Observer.Expect('N.agS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.agR', 'ret=No|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.ahS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.ahR', 'ret=No|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_03()
    begin
        Cells.Cell(Observer, 'N.aiS', 'N', 'aiS');
        Cells.Cell(Observer, 'N.aiR', 'N', 'aiR');
        Cells.Cell(Observer, 'N.ajS', 'N', 'ajS');
        Cells.Cell(Observer, 'N.ajR', 'N', 'ajR');
        Cells.Cell(Observer, 'E.fgS', 'E', 'fgS');
        Cells.Cell(Observer, 'E.fgR', 'E', 'fgR');
        Observer.Expect('N.aiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.aiR', 'ret=No|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.ajS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('N.ajR', 'ret=No|0||R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('E.fgS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a></a>');
        Observer.Expect('E.fgR', 'ret=No|0||<a></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_04()
    begin
        Cells.Cell(Observer, 'E.fhS', 'E', 'fhS');
        Cells.Cell(Observer, 'E.fhR', 'E', 'fhR');
        Cells.Cell(Observer, 'E.fiS', 'E', 'fiS');
        Cells.Cell(Observer, 'E.fiR', 'E', 'fiR');
        Cells.Cell(Observer, 'E.fjS', 'E', 'fjS');
        Cells.Cell(Observer, 'E.fjR', 'E', 'fjR');
        Observer.Expect('E.fhS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a></a>');
        Observer.Expect('E.fhR', 'ret=No|0||<a></a>');
        Observer.Expect('E.fiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a></a>');
        Observer.Expect('E.fiR', 'ret=No|0||<a></a>');
        Observer.Expect('E.fjS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a></a>');
        Observer.Expect('E.fjR', 'ret=No|0||<a></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_05()
    begin
        Cells.Cell(Observer, 'E.agS', 'E', 'agS');
        Cells.Cell(Observer, 'E.agR', 'E', 'agR');
        Cells.Cell(Observer, 'E.ahS', 'E', 'ahS');
        Cells.Cell(Observer, 'E.ahR', 'E', 'ahR');
        Cells.Cell(Observer, 'E.aiS', 'E', 'aiS');
        Cells.Cell(Observer, 'E.aiR', 'E', 'aiR');
        Observer.Expect('E.agS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.agR', 'ret=No|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.ahS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.ahR', 'ret=No|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.aiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.aiR', 'ret=No|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_06()
    begin
        Cells.Cell(Observer, 'E.ajS', 'E', 'ajS');
        Cells.Cell(Observer, 'E.ajR', 'E', 'ajR');
        Cells.Cell(Observer, 'ATX.fgS', 'ATX', 'fgS');
        Cells.Cell(Observer, 'ATX.fgR', 'ATX', 'fgR');
        Cells.Cell(Observer, 'ATX.fhS', 'ATX', 'fhS');
        Cells.Cell(Observer, 'ATX.fhR', 'ATX', 'fhR');
        Observer.Expect('E.ajS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('E.ajR', 'ret=No|0||R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('ATX.fgS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.fgR', 'ret=No|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.fhS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.fhR', 'ret=No|1|T|<a k="v">x</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_07()
    begin
        Cells.Cell(Observer, 'ATX.fiS', 'ATX', 'fiS');
        Cells.Cell(Observer, 'ATX.fiR', 'ATX', 'fiR');
        Cells.Cell(Observer, 'ATX.fjS', 'ATX', 'fjS');
        Cells.Cell(Observer, 'ATX.fjR', 'ATX', 'fjR');
        Cells.Cell(Observer, 'ATX.agS', 'ATX', 'agS');
        Cells.Cell(Observer, 'ATX.agR', 'ATX', 'agR');
        Observer.Expect('ATX.fiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.fiR', 'ret=No|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.fjS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.fjR', 'ret=No|1|T|<a k="v">x</a>');
        Observer.Expect('ATX.agS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.agR', 'ret=No|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_08()
    begin
        Cells.Cell(Observer, 'ATX.ahS', 'ATX', 'ahS');
        Cells.Cell(Observer, 'ATX.ahR', 'ATX', 'ahR');
        Cells.Cell(Observer, 'ATX.aiS', 'ATX', 'aiS');
        Cells.Cell(Observer, 'ATX.aiR', 'ATX', 'aiR');
        Cells.Cell(Observer, 'ATX.ajS', 'ATX', 'ajS');
        Cells.Cell(Observer, 'ATX.ajR', 'ATX', 'ajR');
        Observer.Expect('ATX.ahS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.ahR', 'ret=No|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.aiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.aiR', 'ret=No|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.ajS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('ATX.ajR', 'ret=No|1|T|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_09()
    begin
        Cells.Cell(Observer, 'ATE.fgS', 'ATE', 'fgS');
        Cells.Cell(Observer, 'ATE.fgR', 'ATE', 'fgR');
        Cells.Cell(Observer, 'ATE.fhS', 'ATE', 'fhS');
        Cells.Cell(Observer, 'ATE.fhR', 'ATE', 'fhR');
        Cells.Cell(Observer, 'ATE.fiS', 'ATE', 'fiS');
        Cells.Cell(Observer, 'ATE.fiR', 'ATE', 'fiR');
        Observer.Expect('ATE.fgS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v"></a>');
        Observer.Expect('ATE.fgR', 'ret=No|0||<a k="v"></a>');
        Observer.Expect('ATE.fhS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v"></a>');
        Observer.Expect('ATE.fhR', 'ret=No|0||<a k="v"></a>');
        Observer.Expect('ATE.fiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v"></a>');
        Observer.Expect('ATE.fiR', 'ret=No|0||<a k="v"></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_10()
    begin
        Cells.Cell(Observer, 'ATE.fjS', 'ATE', 'fjS');
        Cells.Cell(Observer, 'ATE.fjR', 'ATE', 'fjR');
        Cells.Cell(Observer, 'ATE.agS', 'ATE', 'agS');
        Cells.Cell(Observer, 'ATE.agR', 'ATE', 'agR');
        Cells.Cell(Observer, 'ATE.ahS', 'ATE', 'ahS');
        Cells.Cell(Observer, 'ATE.ahR', 'ATE', 'ahR');
        Observer.Expect('ATE.fjS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||<a k="v"></a>');
        Observer.Expect('ATE.fjR', 'ret=No|0||<a k="v"></a>');
        Observer.Expect('ATE.agS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.agR', 'ret=No|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.ahS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.ahR', 'ret=No|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_11()
    begin
        Cells.Cell(Observer, 'ATE.aiS', 'ATE', 'aiS');
        Cells.Cell(Observer, 'ATE.aiR', 'ATE', 'aiR');
        Cells.Cell(Observer, 'ATE.ajS', 'ATE', 'ajS');
        Cells.Cell(Observer, 'ATE.ajR', 'ATE', 'ajR');
        Cells.Cell(Observer, 'EL.fgS', 'EL', 'fgS');
        Cells.Cell(Observer, 'EL.fgR', 'EL', 'fgR');
        Observer.Expect('ATE.aiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.aiR', 'ret=No|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.ajS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('ATE.ajR', 'ret=No|0||R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('EL.fgS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.fgR', 'ret=No|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_12()
    begin
        Cells.Cell(Observer, 'EL.fhS', 'EL', 'fhS');
        Cells.Cell(Observer, 'EL.fhR', 'EL', 'fhR');
        Cells.Cell(Observer, 'EL.fiS', 'EL', 'fiS');
        Cells.Cell(Observer, 'EL.fiR', 'EL', 'fiR');
        Cells.Cell(Observer, 'EL.fjS', 'EL', 'fjS');
        Cells.Cell(Observer, 'EL.fjR', 'EL', 'fjR');
        Observer.Expect('EL.fhS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.fhR', 'ret=No|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.fiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.fiR', 'ret=No|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.fjS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Expect('EL.fjR', 'ret=No|1|E|<a>\r\n  <c />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_13()
    begin
        Cells.Cell(Observer, 'EL.agS', 'EL', 'agS');
        Cells.Cell(Observer, 'EL.agR', 'EL', 'agR');
        Cells.Cell(Observer, 'EL.ahS', 'EL', 'ahS');
        Cells.Cell(Observer, 'EL.ahR', 'EL', 'ahR');
        Cells.Cell(Observer, 'EL.aiS', 'EL', 'aiS');
        Cells.Cell(Observer, 'EL.aiR', 'EL', 'aiR');
        Observer.Expect('EL.agS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.agR', 'ret=No|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.ahS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.ahR', 'ret=No|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.aiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.aiR', 'ret=No|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_14()
    begin
        Cells.Cell(Observer, 'EL.ajS', 'EL', 'ajS');
        Cells.Cell(Observer, 'EL.ajR', 'EL', 'ajR');
        Cells.Cell(Observer, 'CM.fgS', 'CM', 'fgS');
        Cells.Cell(Observer, 'CM.fgR', 'CM', 'fgR');
        Cells.Cell(Observer, 'CM.fhS', 'CM', 'fhS');
        Cells.Cell(Observer, 'CM.fhR', 'CM', 'fhR');
        Observer.Expect('EL.ajS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('EL.ajR', 'ret=No|1|E|R=<R>\r\n  <a>\r\n    <c />\r\n  </a>\r\n</R>');
        Observer.Expect('CM.fgS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.fgR', 'ret=No|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.fhS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.fhR', 'ret=No|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_15()
    begin
        Cells.Cell(Observer, 'CM.fiS', 'CM', 'fiS');
        Cells.Cell(Observer, 'CM.fiR', 'CM', 'fiR');
        Cells.Cell(Observer, 'CM.fjS', 'CM', 'fjS');
        Cells.Cell(Observer, 'CM.fjR', 'CM', 'fjR');
        Cells.Cell(Observer, 'CM.agS', 'CM', 'agS');
        Cells.Cell(Observer, 'CM.agR', 'CM', 'agR');
        Observer.Expect('CM.fiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.fiR', 'ret=No|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.fjS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.fjR', 'ret=No|1|C|<a>\r\n  <!--cm-->\r\n</a>');
        Observer.Expect('CM.agS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.agR', 'ret=No|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_16()
    begin
        Cells.Cell(Observer, 'CM.ahS', 'CM', 'ahS');
        Cells.Cell(Observer, 'CM.ahR', 'CM', 'ahR');
        Cells.Cell(Observer, 'CM.aiS', 'CM', 'aiS');
        Cells.Cell(Observer, 'CM.aiR', 'CM', 'aiR');
        Cells.Cell(Observer, 'CM.ajS', 'CM', 'ajS');
        Cells.Cell(Observer, 'CM.ajR', 'CM', 'ajR');
        Observer.Expect('CM.ahS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.ahR', 'ret=No|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.aiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.aiR', 'ret=No|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.ajS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Expect('CM.ajR', 'ret=No|1|C|R=<R>\r\n  <a>\r\n    <!--cm-->\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_17()
    begin
        Cells.Cell(Observer, 'CD.fgS', 'CD', 'fgS');
        Cells.Cell(Observer, 'CD.fgR', 'CD', 'fgR');
        Cells.Cell(Observer, 'CD.fhS', 'CD', 'fhS');
        Cells.Cell(Observer, 'CD.fhR', 'CD', 'fhR');
        Cells.Cell(Observer, 'CD.fiS', 'CD', 'fiS');
        Cells.Cell(Observer, 'CD.fiR', 'CD', 'fiR');
        Observer.Expect('CD.fgS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.fgR', 'ret=No|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.fhS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.fhR', 'ret=No|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.fiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.fiR', 'ret=No|1|D|<a><![CDATA[cd]]></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_18()
    begin
        Cells.Cell(Observer, 'CD.fjS', 'CD', 'fjS');
        Cells.Cell(Observer, 'CD.fjR', 'CD', 'fjR');
        Cells.Cell(Observer, 'CD.agS', 'CD', 'agS');
        Cells.Cell(Observer, 'CD.agR', 'CD', 'agR');
        Cells.Cell(Observer, 'CD.ahS', 'CD', 'ahS');
        Cells.Cell(Observer, 'CD.ahR', 'CD', 'ahR');
        Observer.Expect('CD.fjS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.fjR', 'ret=No|1|D|<a><![CDATA[cd]]></a>');
        Observer.Expect('CD.agS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.agR', 'ret=No|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.ahS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.ahR', 'ret=No|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_19()
    begin
        Cells.Cell(Observer, 'CD.aiS', 'CD', 'aiS');
        Cells.Cell(Observer, 'CD.aiR', 'CD', 'aiR');
        Cells.Cell(Observer, 'CD.ajS', 'CD', 'ajS');
        Cells.Cell(Observer, 'CD.ajR', 'CD', 'ajR');
        Cells.Cell(Observer, 'ATPI.fgS', 'ATPI', 'fgS');
        Cells.Cell(Observer, 'ATPI.fgR', 'ATPI', 'fgR');
        Observer.Expect('CD.aiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.aiR', 'ret=No|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.ajS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('CD.ajR', 'ret=No|1|D|R=<R>\r\n  <a><![CDATA[cd]]></a>\r\n</R>');
        Observer.Expect('ATPI.fgS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.fgR', 'ret=No|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_20()
    begin
        Cells.Cell(Observer, 'ATPI.fhS', 'ATPI', 'fhS');
        Cells.Cell(Observer, 'ATPI.fhR', 'ATPI', 'fhR');
        Cells.Cell(Observer, 'ATPI.fiS', 'ATPI', 'fiS');
        Cells.Cell(Observer, 'ATPI.fiR', 'ATPI', 'fiR');
        Cells.Cell(Observer, 'ATPI.fjS', 'ATPI', 'fjS');
        Cells.Cell(Observer, 'ATPI.fjR', 'ATPI', 'fjR');
        Observer.Expect('ATPI.fhS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.fhR', 'ret=No|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.fiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.fiR', 'ret=No|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.fjS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Expect('ATPI.fjR', 'ret=No|1|P|<a k="v">\r\n  <?pi data?>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_21()
    begin
        Cells.Cell(Observer, 'ATPI.agS', 'ATPI', 'agS');
        Cells.Cell(Observer, 'ATPI.agR', 'ATPI', 'agR');
        Cells.Cell(Observer, 'ATPI.ahS', 'ATPI', 'ahS');
        Cells.Cell(Observer, 'ATPI.ahR', 'ATPI', 'ahR');
        Cells.Cell(Observer, 'ATPI.aiS', 'ATPI', 'aiS');
        Cells.Cell(Observer, 'ATPI.aiR', 'ATPI', 'aiR');
        Observer.Expect('ATPI.agS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.agR', 'ret=No|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.ahS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.ahR', 'ret=No|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.aiS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.aiR', 'ret=No|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_22()
    begin
        Cells.Cell(Observer, 'ATPI.ajS', 'ATPI', 'ajS');
        Cells.Cell(Observer, 'ATPI.ajR', 'ATPI', 'ajR');
        Cells.Cell(Observer, 'SIB.a1S', 'SIB', 'a1S');
        Cells.Cell(Observer, 'SIB.a1R', 'SIB', 'a1R');
        Cells.Cell(Observer, 'SIB.aeS', 'SIB', 'aeS');
        Cells.Cell(Observer, 'SIB.aeR', 'SIB', 'aeR');
        Observer.Expect('ATPI.ajS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('ATPI.ajR', 'ret=No|1|P|R=<R>\r\n  <a k="v">\r\n    <?pi data?>\r\n  </a>\r\n</R>');
        Observer.Expect('SIB.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <s1 />\r\n  <a />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIB.a1R', 'ret=No|0||R=<R>\r\n  <s1 />\r\n  <a />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIB.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <s1 />\r\n  <a />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIB.aeR', 'ret=No|0||R=<R>\r\n  <s1 />\r\n  <a />\r\n  <s2 />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_23()
    begin
        Cells.Cell(Observer, 'SIB.arS', 'SIB', 'arS');
        Cells.Cell(Observer, 'SIB.arR', 'SIB', 'arR');
        Cells.Cell(Observer, 'SIBAT.a1S', 'SIBAT', 'a1S');
        Cells.Cell(Observer, 'SIBAT.a1R', 'SIBAT', 'a1R');
        Cells.Cell(Observer, 'SIBAT.aeS', 'SIBAT', 'aeS');
        Cells.Cell(Observer, 'SIBAT.aeR', 'SIBAT', 'aeR');
        Observer.Expect('SIB.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <s1 />\r\n  <a />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIB.arR', 'ret=No|0||R=<R>\r\n  <s1 />\r\n  <a />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBAT.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <s1 />\r\n  <a k="v" />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBAT.a1R', 'ret=No|0||R=<R>\r\n  <s1 />\r\n  <a k="v" />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBAT.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <s1 />\r\n  <a k="v" />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBAT.aeR', 'ret=No|0||R=<R>\r\n  <s1 />\r\n  <a k="v" />\r\n  <s2 />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_24()
    begin
        Cells.Cell(Observer, 'SIBAT.arS', 'SIBAT', 'arS');
        Cells.Cell(Observer, 'SIBAT.arR', 'SIBAT', 'arR');
        Cells.Cell(Observer, 'SIBX.a1S', 'SIBX', 'a1S');
        Cells.Cell(Observer, 'SIBX.a1R', 'SIBX', 'a1R');
        Cells.Cell(Observer, 'SIBX.aeS', 'SIBX', 'aeS');
        Cells.Cell(Observer, 'SIBX.aeR', 'SIBX', 'aeR');
        Observer.Expect('SIBAT.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||R=<R>\r\n  <s1 />\r\n  <a k="v" />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBAT.arR', 'ret=No|0||R=<R>\r\n  <s1 />\r\n  <a k="v" />\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBX.a1S', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <s1 />\r\n  <a>x</a>\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBX.a1R', 'ret=No|1|T|R=<R>\r\n  <s1 />\r\n  <a>x</a>\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBX.aeS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <s1 />\r\n  <a>x</a>\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBX.aeR', 'ret=No|1|T|R=<R>\r\n  <s1 />\r\n  <a>x</a>\r\n  <s2 />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AttributeNextToEmptyStrings_ManyForms_25()
    begin
        Cells.Cell(Observer, 'SIBX.arS', 'SIBX', 'arS');
        Cells.Cell(Observer, 'SIBX.arR', 'SIBX', 'arR');
        Observer.Expect('SIBX.arS', 'ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|R=<R>\r\n  <s1 />\r\n  <a>x</a>\r\n  <s2 />\r\n</R>');
        Observer.Expect('SIBX.arR', 'ret=No|1|T|R=<R>\r\n  <s1 />\r\n  <a>x</a>\r\n  <s2 />\r\n</R>');
        Observer.Verify();
    end;

}

codeunit 72398 "LT Xml CreateNode Cells"
{
    var
        P: XmlElement;
        Tx: XmlText;
        Tx2: XmlText;
        El: XmlElement;
        El2: XmlElement;
        Cm: XmlComment;
        Cd: XmlCData;
        Pi: XmlProcessingInstruction;
        At: XmlAttribute;
        Nd: XmlNode;
        Nl: XmlNodeList;

    procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Id: Text)
    var
        Ret: Text;
    begin
        Tx := XmlText.Create('t');
        Tx2 := XmlText.Create('u');
        El := XmlElement.Create('c');
        El2 := XmlElement.Create('d');
        Cm := XmlComment.Create('cm');
        Cd := XmlCData.Create('cd');
        Pi := XmlProcessingInstruction.Create('pi', 'data');
        At := XmlAttribute.Create('k', 'v');
        Nd := El.AsXmlNode();
        Nl := El2.GetChildNodes();
        Clear(P);
        Ret := 'ok';
        if not Apply(Id) then
            Ret := 'ERR ' + GetLastErrorText();
        Observer.Observe(Name, Ret + '|' + State() + '|tx=' + Tx.Value);
    end;

    [TryFunction]
    local procedure Apply(Id: Text)
    begin
        case Id of
            'Tx.-':
                P := XmlElement.Create('n', Tx);
            'Tx.e':
                P := XmlElement.Create('n', Tx, '');
            'Tx.x':
                P := XmlElement.Create('n', Tx, 'x');
            'Tx.n':
                P := XmlElement.Create('n', Tx, El2);
            'Tx.t':
                P := XmlElement.Create('n', Tx, Tx2);
            'El.-':
                P := XmlElement.Create('n', El);
            'El.e':
                P := XmlElement.Create('n', El, '');
            'El.x':
                P := XmlElement.Create('n', El, 'x');
            'El.n':
                P := XmlElement.Create('n', El, El2);
            'El.t':
                P := XmlElement.Create('n', El, Tx2);
            'Cm.-':
                P := XmlElement.Create('n', Cm);
            'Cm.e':
                P := XmlElement.Create('n', Cm, '');
            'Cm.x':
                P := XmlElement.Create('n', Cm, 'x');
            'Cm.n':
                P := XmlElement.Create('n', Cm, El2);
            'Cm.t':
                P := XmlElement.Create('n', Cm, Tx2);
            'Cd.-':
                P := XmlElement.Create('n', Cd);
            'Cd.e':
                P := XmlElement.Create('n', Cd, '');
            'Cd.x':
                P := XmlElement.Create('n', Cd, 'x');
            'Cd.n':
                P := XmlElement.Create('n', Cd, El2);
            'Cd.t':
                P := XmlElement.Create('n', Cd, Tx2);
            'Pi.-':
                P := XmlElement.Create('n', Pi);
            'Pi.e':
                P := XmlElement.Create('n', Pi, '');
            'Pi.x':
                P := XmlElement.Create('n', Pi, 'x');
            'Pi.n':
                P := XmlElement.Create('n', Pi, El2);
            'Pi.t':
                P := XmlElement.Create('n', Pi, Tx2);
            'At.-':
                P := XmlElement.Create('n', At);
            'At.e':
                P := XmlElement.Create('n', At, '');
            'At.x':
                P := XmlElement.Create('n', At, 'x');
            'At.n':
                P := XmlElement.Create('n', At, El2);
            'At.t':
                P := XmlElement.Create('n', At, Tx2);
            'Nd.-':
                P := XmlElement.Create('n', Nd);
            'Nd.e':
                P := XmlElement.Create('n', Nd, '');
            'Nd.x':
                P := XmlElement.Create('n', Nd, 'x');
            'Nd.n':
                P := XmlElement.Create('n', Nd, El2);
            'Nd.t':
                P := XmlElement.Create('n', Nd, Tx2);
            'Nl.-':
                P := XmlElement.Create('n', Nl);
            'Nl.e':
                P := XmlElement.Create('n', Nl, '');
            'Nl.x':
                P := XmlElement.Create('n', Nl, 'x');
            'Nl.n':
                P := XmlElement.Create('n', Nl, El2);
            'Nl.t':
                P := XmlElement.Create('n', Nl, Tx2);
            'ns.Tx':
                P := XmlElement.Create('n', 'urn:x', Tx);
            'ns.Tx.e':
                P := XmlElement.Create('n', '', Tx, '');
            'ns2.Tx':
                P := XmlElement.Create('n', Tx, 'urn:x', 'y');
            'ns.El':
                P := XmlElement.Create('n', 'urn:x', El);
            'ns.El.e':
                P := XmlElement.Create('n', '', El, '');
            'ns2.El':
                P := XmlElement.Create('n', El, 'urn:x', 'y');
            'ns.At':
                P := XmlElement.Create('n', 'urn:x', At);
            'ns.At.e':
                P := XmlElement.Create('n', '', At, '');
            'ns2.At':
                P := XmlElement.Create('n', At, 'urn:x', 'y');
        end;
    end;

    local procedure State(): Text
    var
        T: Text;
        N: XmlNode;
        Types: Text;
    begin
        P.WriteTo(T);
        foreach N in P.GetChildNodes() do
            if N.IsXmlElement() then
                Types += 'E'
            else
                if N.IsXmlText() then
                    Types += 'T'
                else
                    if N.IsXmlCData() then
                        Types += 'D'
                    else
                        if N.IsXmlComment() then
                            Types += 'C'
                        else
                            if N.IsXmlProcessingInstruction() then
                                Types += 'P'
                            else
                                Types += '?';
        exit(Format(P.GetChildNodes().Count()) + '|' + Types + '|' + Format(P.IsEmpty()) + '|' + T);
    end;
}

codeunit 72399 "LT Xml CreateNode Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT Xml CreateNode Cells";

    [Test]
    procedure Element_CreateNodeAsSecondArgument_01()
    begin
        Cells.Cell(Observer, 'Tx.-', 'Tx.-');
        Cells.Cell(Observer, 'Tx.e', 'Tx.e');
        Cells.Cell(Observer, 'Tx.x', 'Tx.x');
        Cells.Cell(Observer, 'Tx.n', 'Tx.n');
        Cells.Cell(Observer, 'Tx.t', 'Tx.t');
        Cells.Cell(Observer, 'El.-', 'El.-');
        Observer.Expect('Tx.-', 'ok|1|T|No|<n>t</n>|tx=t');
        Observer.Expect('Tx.e', 'ok|1|T|No|<n>t</n>|tx=t');
        Observer.Expect('Tx.x', 'ok|1|T|No|<n>tx</n>|tx=tx');
        Observer.Expect('Tx.n', 'ok|2|TE|No|<n>t<d /></n>|tx=t');
        Observer.Expect('Tx.t', 'ok|2|TT|No|<n>tu</n>|tx=t');
        Observer.Expect('El.-', 'ok|1|E|No|<n>\r\n  <c />\r\n</n>|tx=t');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CreateNodeAsSecondArgument_02()
    begin
        Cells.Cell(Observer, 'El.e', 'El.e');
        Cells.Cell(Observer, 'El.x', 'El.x');
        Cells.Cell(Observer, 'El.n', 'El.n');
        Cells.Cell(Observer, 'El.t', 'El.t');
        Cells.Cell(Observer, 'Cm.-', 'Cm.-');
        Cells.Cell(Observer, 'Cm.e', 'Cm.e');
        Observer.Expect('El.e', 'ok|1|E|No|<n>\r\n  <c />\r\n</n>|tx=t');
        Observer.Expect('El.x', 'ok|2|ET|No|<n>\r\n  <c />x</n>|tx=t');
        Observer.Expect('El.n', 'ok|2|EE|No|<n>\r\n  <c />\r\n  <d />\r\n</n>|tx=t');
        Observer.Expect('El.t', 'ok|2|ET|No|<n>\r\n  <c />u</n>|tx=t');
        Observer.Expect('Cm.-', 'ok|1|C|No|<n>\r\n  <!--cm-->\r\n</n>|tx=t');
        Observer.Expect('Cm.e', 'ok|1|C|No|<n>\r\n  <!--cm-->\r\n</n>|tx=t');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CreateNodeAsSecondArgument_03()
    begin
        Cells.Cell(Observer, 'Cm.x', 'Cm.x');
        Cells.Cell(Observer, 'Cm.n', 'Cm.n');
        Cells.Cell(Observer, 'Cm.t', 'Cm.t');
        Cells.Cell(Observer, 'Cd.-', 'Cd.-');
        Cells.Cell(Observer, 'Cd.e', 'Cd.e');
        Cells.Cell(Observer, 'Cd.x', 'Cd.x');
        Observer.Expect('Cm.x', 'ok|2|CT|No|<n>\r\n  <!--cm-->x</n>|tx=t');
        Observer.Expect('Cm.n', 'ok|2|CE|No|<n>\r\n  <!--cm-->\r\n  <d />\r\n</n>|tx=t');
        Observer.Expect('Cm.t', 'ok|2|CT|No|<n>\r\n  <!--cm-->u</n>|tx=t');
        Observer.Expect('Cd.-', 'ok|1|D|No|<n><![CDATA[cd]]></n>|tx=t');
        Observer.Expect('Cd.e', 'ok|1|D|No|<n><![CDATA[cd]]></n>|tx=t');
        Observer.Expect('Cd.x', 'ok|2|DT|No|<n><![CDATA[cd]]>x</n>|tx=t');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CreateNodeAsSecondArgument_04()
    begin
        Cells.Cell(Observer, 'Cd.n', 'Cd.n');
        Cells.Cell(Observer, 'Cd.t', 'Cd.t');
        Cells.Cell(Observer, 'Pi.-', 'Pi.-');
        Cells.Cell(Observer, 'Pi.e', 'Pi.e');
        Cells.Cell(Observer, 'Pi.x', 'Pi.x');
        Cells.Cell(Observer, 'Pi.n', 'Pi.n');
        Observer.Expect('Cd.n', 'ok|2|DE|No|<n><![CDATA[cd]]><d /></n>|tx=t');
        Observer.Expect('Cd.t', 'ok|2|DT|No|<n><![CDATA[cd]]>u</n>|tx=t');
        Observer.Expect('Pi.-', 'ok|1|P|No|<n>\r\n  <?pi data?>\r\n</n>|tx=t');
        Observer.Expect('Pi.e', 'ok|1|P|No|<n>\r\n  <?pi data?>\r\n</n>|tx=t');
        Observer.Expect('Pi.x', 'ok|2|PT|No|<n>\r\n  <?pi data?>x</n>|tx=t');
        Observer.Expect('Pi.n', 'ok|2|PE|No|<n>\r\n  <?pi data?>\r\n  <d />\r\n</n>|tx=t');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CreateNodeAsSecondArgument_05()
    begin
        Cells.Cell(Observer, 'Pi.t', 'Pi.t');
        Cells.Cell(Observer, 'At.-', 'At.-');
        Cells.Cell(Observer, 'At.e', 'At.e');
        Cells.Cell(Observer, 'At.x', 'At.x');
        Cells.Cell(Observer, 'At.n', 'At.n');
        Cells.Cell(Observer, 'At.t', 'At.t');
        Observer.Expect('Pi.t', 'ok|2|PT|No|<n>\r\n  <?pi data?>u</n>|tx=t');
        Observer.Expect('At.-', 'ok|0||Yes|<n k="v" />|tx=t');
        Observer.Expect('At.e', 'ok|0||No|<n k="v"></n>|tx=t');
        Observer.Expect('At.x', 'ok|1|T|No|<n k="v">x</n>|tx=t');
        Observer.Expect('At.n', 'ok|1|E|No|<n k="v">\r\n  <d />\r\n</n>|tx=t');
        Observer.Expect('At.t', 'ok|1|T|No|<n k="v">u</n>|tx=t');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CreateNodeAsSecondArgument_06()
    begin
        Cells.Cell(Observer, 'Nd.-', 'Nd.-');
        Cells.Cell(Observer, 'Nd.e', 'Nd.e');
        Cells.Cell(Observer, 'Nd.x', 'Nd.x');
        Cells.Cell(Observer, 'Nd.n', 'Nd.n');
        Cells.Cell(Observer, 'Nd.t', 'Nd.t');
        Cells.Cell(Observer, 'Nl.-', 'Nl.-');
        Observer.Expect('Nd.-', 'ok|1|E|No|<n>\r\n  <c />\r\n</n>|tx=t');
        Observer.Expect('Nd.e', 'ok|1|E|No|<n>\r\n  <c />\r\n</n>|tx=t');
        Observer.Expect('Nd.x', 'ok|2|ET|No|<n>\r\n  <c />x</n>|tx=t');
        Observer.Expect('Nd.n', 'ok|2|EE|No|<n>\r\n  <c />\r\n  <d />\r\n</n>|tx=t');
        Observer.Expect('Nd.t', 'ok|2|ET|No|<n>\r\n  <c />u</n>|tx=t');
        Observer.Expect('Nl.-', 'ok|0||Yes|<n />|tx=t');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CreateNodeAsSecondArgument_07()
    begin
        Cells.Cell(Observer, 'Nl.e', 'Nl.e');
        Cells.Cell(Observer, 'Nl.x', 'Nl.x');
        Cells.Cell(Observer, 'Nl.n', 'Nl.n');
        Cells.Cell(Observer, 'Nl.t', 'Nl.t');
        Cells.Cell(Observer, 'ns.Tx', 'ns.Tx');
        Cells.Cell(Observer, 'ns.Tx.e', 'ns.Tx.e');
        Observer.Expect('Nl.e', 'ok|0||No|<n></n>|tx=t');
        Observer.Expect('Nl.x', 'ok|1|T|No|<n>x</n>|tx=t');
        Observer.Expect('Nl.n', 'ok|1|E|No|<n>\r\n  <d />\r\n</n>|tx=t');
        Observer.Expect('Nl.t', 'ok|1|T|No|<n>u</n>|tx=t');
        Observer.Expect('ns.Tx', 'ok|1|T|No|<n xmlns="urn:x">t</n>|tx=t');
        Observer.Expect('ns.Tx.e', 'ok|1|T|No|<n>t</n>|tx=t');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CreateNodeAsSecondArgument_08()
    begin
        Cells.Cell(Observer, 'ns2.Tx', 'ns2.Tx');
        Cells.Cell(Observer, 'ns.El', 'ns.El');
        Cells.Cell(Observer, 'ns.El.e', 'ns.El.e');
        Cells.Cell(Observer, 'ns2.El', 'ns2.El');
        Cells.Cell(Observer, 'ns.At', 'ns.At');
        Cells.Cell(Observer, 'ns.At.e', 'ns.At.e');
        Observer.Expect('ns2.Tx', 'ok|1|T|No|<n>turn:xy</n>|tx=turn:xy');
        Observer.Expect('ns.El', 'ok|1|E|No|<n xmlns="urn:x">\r\n  <c xmlns="" />\r\n</n>|tx=t');
        Observer.Expect('ns.El.e', 'ok|1|E|No|<n>\r\n  <c />\r\n</n>|tx=t');
        Observer.Expect('ns2.El', 'ok|2|ET|No|<n>\r\n  <c />urn:xy</n>|tx=t');
        Observer.Expect('ns.At', 'ok|0||Yes|<n k="v" xmlns="urn:x" />|tx=t');
        Observer.Expect('ns.At.e', 'ok|0||No|<n k="v"></n>|tx=t');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CreateNodeAsSecondArgument_09()
    begin
        Cells.Cell(Observer, 'ns2.At', 'ns2.At');
        Observer.Expect('ns2.At', 'ok|1|T|No|<n k="v">urn:xy</n>|tx=t');
        Observer.Verify();
    end;

}
