// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers.
// Facts (the three BC versions gave the same value for every cell): an element has an "end tag" state. It is written <P></P> and answers IsEmpty No when it has no child node and is in that state; with no child node and without it, it is written <P /> and answers IsEmpty Yes.
// The state is entered by an empty string given to Create (three or more arguments), Add, AddFirst or ReplaceNodes, by ReplaceWith('') of the only child element, by ReplaceWith('') of the only text child, and by reading <a></a>. The five sources of the empty string behave the same afterwards.
// The state ends when the last child node is removed (Remove of an element or a text child, one or two children), with RemoveNodes, and with ReplaceNodes of an attribute, an element, a text or an XmlText: the element is then written <P /> (or <P k="v" /> with an attribute) and answers IsEmpty Yes. ReplaceNodes('') puts any element, read <a></a>, <a/> and <a><x/></a> too, into the state. Adding an attribute keeps the state.
// AddFirst and AddAfterSelf of an attribute raise NavNCLArgumentException as a statement and answer false with the return value used, in every state measured, also on an element without attribute and without child node. Add of an attribute works and answers true. Remove of a lone element raises InvalidOperation as a statement and answers false with the return value used; Add(P) and AddFirst(P) add a copy of P (with its state) and answer true, in every state.
// Related on master (not repeated here): tests/al-language/datatypes/xmlelement/data-type/PnAXmlEmptyTextContent.al measures what an empty string adds to an XmlElement (Create, Add, AddFirst, ReplaceNodes, sibling operations), IsEmpty after RemoveNodes and after Remove of the only child of an element that never held the empty string, and read <a></a> versus <a/>. This file measures the transitions after an element got the empty string, per state.
// BC versions: 27, 28, 29
//
// Cell: one step of a sequence on a subject element P. A sequence is a list of operations separated by ';'. The value of a step is
// <operation>><result>|<child count>|<child node types E element, T text, D CDATA>|<IsEmpty>|[<InnerText>]|<WriteTo of P>, plus |R=<WriteTo of the parent R> where P was added to a parent R.
// A result is ok, ERR <error text>, or ret=<value> where the operation was written with its return value used.
// Operations: a1/a2 P.Add(c1/c2); r1/r2 c1/c2.Remove(); rn P.RemoveNodes(); at P.Add('a'); rt Remove of the first text child; wt ReplaceWith('') of the first text child;
// rpe/rpa/rpb/rpt/rpx P.ReplaceNodes('') / (attribute) / (element c1) / ('x') / (XmlText 'x'); ra attribute.Remove();
// afS/afR P.AddFirst(attribute) as a statement / with the return value used; adS/adR P.Add(attribute); aaS/aaR P.AddAfterSelf(attribute) (after wrap: P added to a parent R);
// rmS/rmR P.Remove(); seS/seR P.Add(P); sfS/sfR P.AddFirst(P).
// States of P: N Create(P); CR Create(P, '', ''); AD Create(P) then Add(''); AF Create(P) then AddFirst(''); RN P with child c0 then ReplaceNodes('');
// RW P with child c0 then c0.ReplaceWith(''); PD parsed <a></a>; PS parsed <a/>; PX parsed <a><x/></a>; BA Create(a, '', attribute); BB Create(a, '', attribute, ''); BC BA then Add('');
// BD BA then AddFirst(''); BE Create(a, '', attribute, 'x'); BN Create(a); BF Create(a, '', ''); BG Create(a) then Add(c1); BH Create(a, '', attribute, c0); LA Create(a); LB Create(a, '', ''); LC Create(a) then Add(''); LD Create(a, '', 'x'); LE Create(a, '').

codeunit 72382 "LT Xml EmptyStr Cells"
{
    var
        P: XmlElement;
        R: XmlElement;
        C0: XmlElement;
        C1: XmlElement;
        C2: XmlElement;
        A: XmlAttribute;
        A2: XmlAttribute;
        HasR: Boolean;

    procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; StateId: Text; Sequence: Text)
    var
        Op: Text;
        Ret: Text;
        Step: Integer;
    begin
        Build(StateId);
        Observer.Observe(Name + '_i', State());
        foreach Op in Sequence.Split(';') do begin
            Step += 1;
            Ret := 'ok';
            if not Apply(Op, Ret) then
                Ret := 'ERR ' + GetLastErrorText();
            Observer.Observe(Name + '_' + Format(Step), Op + '>' + Ret + '|' + State());
        end;
    end;

    local procedure Build(StateId: Text)
    var
        D: XmlDocument;
        Ab: XmlAttribute;
    begin
        HasR := false;
        C0 := XmlElement.Create('c0');
        C1 := XmlElement.Create('c1');
        C2 := XmlElement.Create('c2');
        A := XmlAttribute.Create('k', 'v');
        A2 := XmlAttribute.Create('k2', 'v2');
        Ab := XmlAttribute.Create('k', 'v');
        case StateId of
            'N':
                P := XmlElement.Create('P');
            'CR':
                P := XmlElement.Create('P', '', '');
            'AD':
                begin
                    P := XmlElement.Create('P');
                    P.Add('');
                end;
            'AF':
                begin
                    P := XmlElement.Create('P');
                    P.AddFirst('');
                end;
            'RN':
                begin
                    P := XmlElement.Create('P');
                    P.Add(C0);
                    P.ReplaceNodes('');
                end;
            'RW':
                begin
                    P := XmlElement.Create('P');
                    P.Add(C0);
                    C0.ReplaceWith('');
                end;
            'PD':
                begin
                    XmlDocument.ReadFrom('<a></a>', D);
                    D.GetRoot(P);
                end;
            'PS':
                begin
                    XmlDocument.ReadFrom('<a/>', D);
                    D.GetRoot(P);
                end;
            'PX':
                begin
                    XmlDocument.ReadFrom('<a><x/></a>', D);
                    D.GetRoot(P);
                end;
            'BA':
                P := XmlElement.Create('a', '', Ab);
            'BB':
                P := XmlElement.Create('a', '', Ab, '');
            'BC':
                begin
                    P := XmlElement.Create('a', '', Ab);
                    P.Add('');
                end;
            'BD':
                begin
                    P := XmlElement.Create('a', '', Ab);
                    P.AddFirst('');
                end;
            'BE':
                P := XmlElement.Create('a', '', Ab, 'x');
            'BN':
                P := XmlElement.Create('a');
            'BF':
                P := XmlElement.Create('a', '', '');
            'BG':
                begin
                    P := XmlElement.Create('a');
                    P.Add(C1);
                end;
            'BH':
                P := XmlElement.Create('a', '', Ab, C0);
            'LA':
                P := XmlElement.Create('a');
            'LB':
                P := XmlElement.Create('a', '', '');
            'LC':
                begin
                    P := XmlElement.Create('a');
                    P.Add('');
                end;
            'LD':
                P := XmlElement.Create('a', '', 'x');
            'LE':
                P := XmlElement.Create('a', '');
        end;
    end;

    [TryFunction]
    local procedure Apply(Op: Text; var Ret: Text)
    var
        N: XmlNode;
        Ok: Boolean;
    begin
        case Op of
            'a1':
                P.Add(C1);
            'a2':
                P.Add(C2);
            'r1':
                C1.Remove();
            'r2':
                C2.Remove();
            'rn':
                P.RemoveNodes();
            'at':
                P.Add('a');
            'rt':
                begin
                    FirstText(N);
                    N.Remove();
                end;
            'wt':
                begin
                    FirstText(N);
                    N.ReplaceWith('');
                end;
            'rpe':
                P.ReplaceNodes('');
            'rpa':
                P.ReplaceNodes(A);
            'rpb':
                P.ReplaceNodes(C1);
            'rpt':
                P.ReplaceNodes('x');
            'rpx':
                P.ReplaceNodes(XmlText.Create('x'));
            'ra':
                A.Remove();
            'wrap':
                begin
                    R := XmlElement.Create('R');
                    R.Add(P);
                    HasR := true;
                end;
            'afS':
                P.AddFirst(A2);
            'afR':
                begin
                    Ok := P.AddFirst(A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'adS':
                P.Add(A2);
            'adR':
                begin
                    Ok := P.Add(A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'aaS':
                P.AddAfterSelf(A2);
            'aaR':
                begin
                    Ok := P.AddAfterSelf(A2);
                    Ret := 'ret=' + Format(Ok);
                end;
            'rmS':
                P.Remove();
            'rmR':
                begin
                    Ok := P.Remove();
                    Ret := 'ret=' + Format(Ok);
                end;
            'seS':
                P.Add(P);
            'seR':
                begin
                    Ok := P.Add(P);
                    Ret := 'ret=' + Format(Ok);
                end;
            'sfS':
                P.AddFirst(P);
            'sfR':
                begin
                    Ok := P.AddFirst(P);
                    Ret := 'ret=' + Format(Ok);
                end;
            else
                Error('unknown operation %1', Op);
        end;
    end;

    local procedure FirstText(var Found: XmlNode)
    var
        N: XmlNode;
    begin
        foreach N in P.GetChildNodes() do
            if N.IsXmlText() then begin
                Found := N;
                exit;
            end;
        Error('no text child');
    end;

    local procedure State(): Text
    var
        T: Text;
        TR: Text;
        Result: Text;
    begin
        P.WriteTo(T);
        Result := Format(P.GetChildNodes().Count()) + '|' + Types(P.GetChildNodes()) + '|' + Format(P.IsEmpty()) + '|[' + P.InnerText() + ']|' + T;
        if HasR then begin
            R.WriteTo(TR);
            Result += '|R=' + TR;
        end;
        exit(Result);
    end;

    local procedure Types(Nodes: XmlNodeList): Text
    var
        N: XmlNode;
        Result: Text;
    begin
        foreach N in Nodes do
            if N.IsXmlElement() then
                Result += 'E'
            else
                if N.IsXmlText() then
                    Result += 'T'
                else
                    if N.IsXmlCData() then
                        Result += 'D'
                    else
                        Result += '?';
        exit(Result);
    end;
}

codeunit 72383 "LT Xml EmptyStr Sources"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT Xml EmptyStr Cells";

    [Test]
    procedure Element_ChildrenAddedAndRemoved_Control_N()
    // CLAIM: the transitions after Add and Remove of children, on an element that never held the empty string.
    begin
        Cells.Cell(Observer, 'N1', 'N', 'a1;r1');
        Cells.Cell(Observer, 'N2', 'N', 'a1;a2;r1;r2');
        Cells.Cell(Observer, 'N3', 'N', 'a1;a2;rn');
        Observer.Expect('N1_i', '0||Yes|[]|<P />');
        Observer.Expect('N1_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('N1_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('N2_i', '0||Yes|[]|<P />');
        Observer.Expect('N2_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('N2_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('N2_3', 'r1>ok|1|E|No|[]|<P>\r\n  <c2 />\r\n</P>');
        Observer.Expect('N2_4', 'r2>ok|0||Yes|[]|<P />');
        Observer.Expect('N3_i', '0||Yes|[]|<P />');
        Observer.Expect('N3_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('N3_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('N3_3', 'rn>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_TextNodes_Control_N()
    // CLAIM: the transitions after a text node was added, on an element that never held the empty string.
    begin
        Cells.Cell(Observer, 'N4', 'N', 'at;rt');
        Cells.Cell(Observer, 'N5', 'N', 'at;wt');
        Cells.Cell(Observer, 'N6', 'N', 'a1;at;wt;r1');
        Cells.Cell(Observer, 'N7', 'N', 'at;wt;a1;r1');
        Observer.Expect('N4_i', '0||Yes|[]|<P />');
        Observer.Expect('N4_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('N4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('N5_i', '0||Yes|[]|<P />');
        Observer.Expect('N5_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('N5_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('N6_i', '0||Yes|[]|<P />');
        Observer.Expect('N6_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('N6_2', 'at>ok|2|ET|No|[a]|<P>\r\n  <c1 />a</P>');
        Observer.Expect('N6_3', 'wt>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('N6_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('N7_i', '0||Yes|[]|<P />');
        Observer.Expect('N7_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('N7_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('N7_3', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('N7_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ChildrenAddedAndRemoved_EmptyStringFromCreate()
    // CLAIM: the transitions after Add and Remove of children, on an element made by Create(Name, Ns, '').
    begin
        Cells.Cell(Observer, 'CR1', 'CR', 'a1;r1');
        Cells.Cell(Observer, 'CR2', 'CR', 'a1;a2;r1;r2');
        Cells.Cell(Observer, 'CR3', 'CR', 'a1;a2;rn');
        Observer.Expect('CR1_i', '0||No|[]|<P></P>');
        Observer.Expect('CR1_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('CR1_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('CR2_i', '0||No|[]|<P></P>');
        Observer.Expect('CR2_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('CR2_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('CR2_3', 'r1>ok|1|E|No|[]|<P>\r\n  <c2 />\r\n</P>');
        Observer.Expect('CR2_4', 'r2>ok|0||Yes|[]|<P />');
        Observer.Expect('CR3_i', '0||No|[]|<P></P>');
        Observer.Expect('CR3_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('CR3_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('CR3_3', 'rn>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_TextNodes_EmptyStringFromCreate()
    // CLAIM: the transitions after a text node was added, on an element made by Create(Name, Ns, '').
    begin
        Cells.Cell(Observer, 'CR4', 'CR', 'at;rt');
        Cells.Cell(Observer, 'CR5', 'CR', 'at;wt');
        Cells.Cell(Observer, 'CR6', 'CR', 'a1;at;wt;r1');
        Cells.Cell(Observer, 'CR7', 'CR', 'at;wt;a1;r1');
        Observer.Expect('CR4_i', '0||No|[]|<P></P>');
        Observer.Expect('CR4_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('CR4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('CR5_i', '0||No|[]|<P></P>');
        Observer.Expect('CR5_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('CR5_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('CR6_i', '0||No|[]|<P></P>');
        Observer.Expect('CR6_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('CR6_2', 'at>ok|2|ET|No|[a]|<P>\r\n  <c1 />a</P>');
        Observer.Expect('CR6_3', 'wt>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('CR6_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('CR7_i', '0||No|[]|<P></P>');
        Observer.Expect('CR7_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('CR7_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('CR7_3', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('CR7_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ChildrenAddedAndRemoved_EmptyStringFromAdd()
    // CLAIM: the transitions after Add and Remove of children, on an element that got the empty string from Add.
    begin
        Cells.Cell(Observer, 'AD1', 'AD', 'a1;r1');
        Cells.Cell(Observer, 'AD2', 'AD', 'a1;a2;r1;r2');
        Cells.Cell(Observer, 'AD3', 'AD', 'a1;a2;rn');
        Observer.Expect('AD1_i', '0||No|[]|<P></P>');
        Observer.Expect('AD1_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AD1_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('AD2_i', '0||No|[]|<P></P>');
        Observer.Expect('AD2_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AD2_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('AD2_3', 'r1>ok|1|E|No|[]|<P>\r\n  <c2 />\r\n</P>');
        Observer.Expect('AD2_4', 'r2>ok|0||Yes|[]|<P />');
        Observer.Expect('AD3_i', '0||No|[]|<P></P>');
        Observer.Expect('AD3_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AD3_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('AD3_3', 'rn>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_TextNodes_EmptyStringFromAdd()
    // CLAIM: the transitions after a text node was added, on an element that got the empty string from Add.
    begin
        Cells.Cell(Observer, 'AD4', 'AD', 'at;rt');
        Cells.Cell(Observer, 'AD5', 'AD', 'at;wt');
        Cells.Cell(Observer, 'AD6', 'AD', 'a1;at;wt;r1');
        Cells.Cell(Observer, 'AD7', 'AD', 'at;wt;a1;r1');
        Observer.Expect('AD4_i', '0||No|[]|<P></P>');
        Observer.Expect('AD4_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('AD4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('AD5_i', '0||No|[]|<P></P>');
        Observer.Expect('AD5_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('AD5_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('AD6_i', '0||No|[]|<P></P>');
        Observer.Expect('AD6_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AD6_2', 'at>ok|2|ET|No|[a]|<P>\r\n  <c1 />a</P>');
        Observer.Expect('AD6_3', 'wt>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AD6_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('AD7_i', '0||No|[]|<P></P>');
        Observer.Expect('AD7_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('AD7_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('AD7_3', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AD7_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ChildrenAddedAndRemoved_EmptyStringFromAddFirst()
    // CLAIM: the transitions after Add and Remove of children, on an element that got the empty string from AddFirst.
    begin
        Cells.Cell(Observer, 'AF1', 'AF', 'a1;r1');
        Cells.Cell(Observer, 'AF2', 'AF', 'a1;a2;r1;r2');
        Cells.Cell(Observer, 'AF3', 'AF', 'a1;a2;rn');
        Observer.Expect('AF1_i', '0||No|[]|<P></P>');
        Observer.Expect('AF1_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AF1_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('AF2_i', '0||No|[]|<P></P>');
        Observer.Expect('AF2_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AF2_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('AF2_3', 'r1>ok|1|E|No|[]|<P>\r\n  <c2 />\r\n</P>');
        Observer.Expect('AF2_4', 'r2>ok|0||Yes|[]|<P />');
        Observer.Expect('AF3_i', '0||No|[]|<P></P>');
        Observer.Expect('AF3_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AF3_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('AF3_3', 'rn>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_TextNodes_EmptyStringFromAddFirst()
    // CLAIM: the transitions after a text node was added, on an element that got the empty string from AddFirst.
    begin
        Cells.Cell(Observer, 'AF4', 'AF', 'at;rt');
        Cells.Cell(Observer, 'AF5', 'AF', 'at;wt');
        Cells.Cell(Observer, 'AF6', 'AF', 'a1;at;wt;r1');
        Cells.Cell(Observer, 'AF7', 'AF', 'at;wt;a1;r1');
        Observer.Expect('AF4_i', '0||No|[]|<P></P>');
        Observer.Expect('AF4_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('AF4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('AF5_i', '0||No|[]|<P></P>');
        Observer.Expect('AF5_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('AF5_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('AF6_i', '0||No|[]|<P></P>');
        Observer.Expect('AF6_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AF6_2', 'at>ok|2|ET|No|[a]|<P>\r\n  <c1 />a</P>');
        Observer.Expect('AF6_3', 'wt>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AF6_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('AF7_i', '0||No|[]|<P></P>');
        Observer.Expect('AF7_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('AF7_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('AF7_3', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('AF7_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ChildrenAddedAndRemoved_EmptyStringFromReplaceNodes()
    // CLAIM: the transitions after Add and Remove of children, on an element that got the empty string from ReplaceNodes.
    begin
        Cells.Cell(Observer, 'RN1', 'RN', 'a1;r1');
        Cells.Cell(Observer, 'RN2', 'RN', 'a1;a2;r1;r2');
        Cells.Cell(Observer, 'RN3', 'RN', 'a1;a2;rn');
        Observer.Expect('RN1_i', '0||No|[]|<P></P>');
        Observer.Expect('RN1_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RN1_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('RN2_i', '0||No|[]|<P></P>');
        Observer.Expect('RN2_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RN2_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('RN2_3', 'r1>ok|1|E|No|[]|<P>\r\n  <c2 />\r\n</P>');
        Observer.Expect('RN2_4', 'r2>ok|0||Yes|[]|<P />');
        Observer.Expect('RN3_i', '0||No|[]|<P></P>');
        Observer.Expect('RN3_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RN3_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('RN3_3', 'rn>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_TextNodes_EmptyStringFromReplaceNodes()
    // CLAIM: the transitions after a text node was added, on an element that got the empty string from ReplaceNodes.
    begin
        Cells.Cell(Observer, 'RN4', 'RN', 'at;rt');
        Cells.Cell(Observer, 'RN5', 'RN', 'at;wt');
        Cells.Cell(Observer, 'RN6', 'RN', 'a1;at;wt;r1');
        Cells.Cell(Observer, 'RN7', 'RN', 'at;wt;a1;r1');
        Observer.Expect('RN4_i', '0||No|[]|<P></P>');
        Observer.Expect('RN4_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('RN4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('RN5_i', '0||No|[]|<P></P>');
        Observer.Expect('RN5_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('RN5_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('RN6_i', '0||No|[]|<P></P>');
        Observer.Expect('RN6_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RN6_2', 'at>ok|2|ET|No|[a]|<P>\r\n  <c1 />a</P>');
        Observer.Expect('RN6_3', 'wt>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RN6_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('RN7_i', '0||No|[]|<P></P>');
        Observer.Expect('RN7_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('RN7_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('RN7_3', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RN7_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ChildrenAddedAndRemoved_EmptyStringFromReplaceWith()
    // CLAIM: the transitions after Add and Remove of children, on an element whose only child was replaced with the empty string.
    begin
        Cells.Cell(Observer, 'RW1', 'RW', 'a1;r1');
        Cells.Cell(Observer, 'RW2', 'RW', 'a1;a2;r1;r2');
        Cells.Cell(Observer, 'RW3', 'RW', 'a1;a2;rn');
        Observer.Expect('RW1_i', '0||No|[]|<P></P>');
        Observer.Expect('RW1_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RW1_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('RW2_i', '0||No|[]|<P></P>');
        Observer.Expect('RW2_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RW2_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('RW2_3', 'r1>ok|1|E|No|[]|<P>\r\n  <c2 />\r\n</P>');
        Observer.Expect('RW2_4', 'r2>ok|0||Yes|[]|<P />');
        Observer.Expect('RW3_i', '0||No|[]|<P></P>');
        Observer.Expect('RW3_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RW3_2', 'a2>ok|2|EE|No|[]|<P>\r\n  <c1 />\r\n  <c2 />\r\n</P>');
        Observer.Expect('RW3_3', 'rn>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_TextNodes_EmptyStringFromReplaceWith()
    // CLAIM: the transitions after a text node was added, on an element whose only child was replaced with the empty string.
    begin
        Cells.Cell(Observer, 'RW4', 'RW', 'at;rt');
        Cells.Cell(Observer, 'RW5', 'RW', 'at;wt');
        Cells.Cell(Observer, 'RW6', 'RW', 'a1;at;wt;r1');
        Cells.Cell(Observer, 'RW7', 'RW', 'at;wt;a1;r1');
        Observer.Expect('RW4_i', '0||No|[]|<P></P>');
        Observer.Expect('RW4_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('RW4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('RW5_i', '0||No|[]|<P></P>');
        Observer.Expect('RW5_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('RW5_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('RW6_i', '0||No|[]|<P></P>');
        Observer.Expect('RW6_1', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RW6_2', 'at>ok|2|ET|No|[a]|<P>\r\n  <c1 />a</P>');
        Observer.Expect('RW6_3', 'wt>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RW6_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('RW7_i', '0||No|[]|<P></P>');
        Observer.Expect('RW7_1', 'at>ok|1|T|No|[a]|<P>a</P>');
        Observer.Expect('RW7_2', 'wt>ok|0||No|[]|<P></P>');
        Observer.Expect('RW7_3', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RW7_4', 'r1>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_Control_AttributeElementText()
    // CLAIM: ReplaceNodes with an attribute, an element and a text on an element that never held the empty string, then the removal of the new node.
    begin
        Cells.Cell(Observer, 'NR1', 'N', 'rpa;ra');
        Cells.Cell(Observer, 'NR2', 'N', 'rpb;r1');
        Cells.Cell(Observer, 'NR3', 'N', 'rpt;rt');
        Observer.Expect('NR1_i', '0||Yes|[]|<P />');
        Observer.Expect('NR1_1', 'rpa>ok|0||Yes|[]|<P k="v" />');
        Observer.Expect('NR1_2', 'ra>ok|0||Yes|[]|<P />');
        Observer.Expect('NR2_i', '0||Yes|[]|<P />');
        Observer.Expect('NR2_1', 'rpb>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('NR2_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('NR3_i', '0||Yes|[]|<P />');
        Observer.Expect('NR3_1', 'rpt>ok|1|T|No|[x]|<P>x</P>');
        Observer.Expect('NR3_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_Control_XmlTextEmptyStringAttributeThenChild()
    // CLAIM: ReplaceNodes with an XmlText, with the empty string and with an attribute on an element that never held the empty string, then a child element added and removed.
    begin
        Cells.Cell(Observer, 'NR4', 'N', 'rpx;rt');
        Cells.Cell(Observer, 'NR5', 'N', 'rpe;a1;r1');
        Cells.Cell(Observer, 'NR6', 'N', 'rpa;a1;r1');
        Observer.Expect('NR4_i', '0||Yes|[]|<P />');
        Observer.Expect('NR4_1', 'rpx>ok|1|T|No|[x]|<P>x</P>');
        Observer.Expect('NR4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('NR5_i', '0||Yes|[]|<P />');
        Observer.Expect('NR5_1', 'rpe>ok|0||No|[]|<P></P>');
        Observer.Expect('NR5_2', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('NR5_3', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('NR6_i', '0||Yes|[]|<P />');
        Observer.Expect('NR6_1', 'rpa>ok|0||Yes|[]|<P k="v" />');
        Observer.Expect('NR6_2', 'a1>ok|1|E|No|[]|<P k="v">\r\n  <c1 />\r\n</P>');
        Observer.Expect('NR6_3', 'r1>ok|0||Yes|[]|<P k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_EmptyStringFromCreate_AttributeElementText()
    // CLAIM: ReplaceNodes with an attribute, an element and a text on an element made by Create(Name, Ns, ''), then the removal of the new node.
    begin
        Cells.Cell(Observer, 'CRR1', 'CR', 'rpa;ra');
        Cells.Cell(Observer, 'CRR2', 'CR', 'rpb;r1');
        Cells.Cell(Observer, 'CRR3', 'CR', 'rpt;rt');
        Observer.Expect('CRR1_i', '0||No|[]|<P></P>');
        Observer.Expect('CRR1_1', 'rpa>ok|0||Yes|[]|<P k="v" />');
        Observer.Expect('CRR1_2', 'ra>ok|0||Yes|[]|<P />');
        Observer.Expect('CRR2_i', '0||No|[]|<P></P>');
        Observer.Expect('CRR2_1', 'rpb>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('CRR2_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('CRR3_i', '0||No|[]|<P></P>');
        Observer.Expect('CRR3_1', 'rpt>ok|1|T|No|[x]|<P>x</P>');
        Observer.Expect('CRR3_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_EmptyStringFromCreate_XmlTextEmptyStringAttributeThenChild()
    // CLAIM: ReplaceNodes with an XmlText, with the empty string and with an attribute on an element made by Create(Name, Ns, ''), then a child element added and removed.
    begin
        Cells.Cell(Observer, 'CRR4', 'CR', 'rpx;rt');
        Cells.Cell(Observer, 'CRR5', 'CR', 'rpe;a1;r1');
        Cells.Cell(Observer, 'CRR6', 'CR', 'rpa;a1;r1');
        Observer.Expect('CRR4_i', '0||No|[]|<P></P>');
        Observer.Expect('CRR4_1', 'rpx>ok|1|T|No|[x]|<P>x</P>');
        Observer.Expect('CRR4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('CRR5_i', '0||No|[]|<P></P>');
        Observer.Expect('CRR5_1', 'rpe>ok|0||No|[]|<P></P>');
        Observer.Expect('CRR5_2', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('CRR5_3', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('CRR6_i', '0||No|[]|<P></P>');
        Observer.Expect('CRR6_1', 'rpa>ok|0||Yes|[]|<P k="v" />');
        Observer.Expect('CRR6_2', 'a1>ok|1|E|No|[]|<P k="v">\r\n  <c1 />\r\n</P>');
        Observer.Expect('CRR6_3', 'r1>ok|0||Yes|[]|<P k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_EmptyStringFromAdd_AttributeElementText()
    // CLAIM: ReplaceNodes with an attribute, an element and a text on an element that got the empty string from Add, then the removal of the new node.
    begin
        Cells.Cell(Observer, 'ADR1', 'AD', 'rpa;ra');
        Cells.Cell(Observer, 'ADR2', 'AD', 'rpb;r1');
        Cells.Cell(Observer, 'ADR3', 'AD', 'rpt;rt');
        Observer.Expect('ADR1_i', '0||No|[]|<P></P>');
        Observer.Expect('ADR1_1', 'rpa>ok|0||Yes|[]|<P k="v" />');
        Observer.Expect('ADR1_2', 'ra>ok|0||Yes|[]|<P />');
        Observer.Expect('ADR2_i', '0||No|[]|<P></P>');
        Observer.Expect('ADR2_1', 'rpb>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('ADR2_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('ADR3_i', '0||No|[]|<P></P>');
        Observer.Expect('ADR3_1', 'rpt>ok|1|T|No|[x]|<P>x</P>');
        Observer.Expect('ADR3_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_EmptyStringFromAdd_XmlTextEmptyStringAttributeThenChild()
    // CLAIM: ReplaceNodes with an XmlText, with the empty string and with an attribute on an element that got the empty string from Add, then a child element added and removed.
    begin
        Cells.Cell(Observer, 'ADR4', 'AD', 'rpx;rt');
        Cells.Cell(Observer, 'ADR5', 'AD', 'rpe;a1;r1');
        Cells.Cell(Observer, 'ADR6', 'AD', 'rpa;a1;r1');
        Observer.Expect('ADR4_i', '0||No|[]|<P></P>');
        Observer.Expect('ADR4_1', 'rpx>ok|1|T|No|[x]|<P>x</P>');
        Observer.Expect('ADR4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('ADR5_i', '0||No|[]|<P></P>');
        Observer.Expect('ADR5_1', 'rpe>ok|0||No|[]|<P></P>');
        Observer.Expect('ADR5_2', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('ADR5_3', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('ADR6_i', '0||No|[]|<P></P>');
        Observer.Expect('ADR6_1', 'rpa>ok|0||Yes|[]|<P k="v" />');
        Observer.Expect('ADR6_2', 'a1>ok|1|E|No|[]|<P k="v">\r\n  <c1 />\r\n</P>');
        Observer.Expect('ADR6_3', 'r1>ok|0||Yes|[]|<P k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_EmptyStringFromReplaceWith_AttributeElementText()
    // CLAIM: ReplaceNodes with an attribute, an element and a text on an element whose only child was replaced with the empty string, then the removal of the new node.
    begin
        Cells.Cell(Observer, 'RWR1', 'RW', 'rpa;ra');
        Cells.Cell(Observer, 'RWR2', 'RW', 'rpb;r1');
        Cells.Cell(Observer, 'RWR3', 'RW', 'rpt;rt');
        Observer.Expect('RWR1_i', '0||No|[]|<P></P>');
        Observer.Expect('RWR1_1', 'rpa>ok|0||Yes|[]|<P k="v" />');
        Observer.Expect('RWR1_2', 'ra>ok|0||Yes|[]|<P />');
        Observer.Expect('RWR2_i', '0||No|[]|<P></P>');
        Observer.Expect('RWR2_1', 'rpb>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RWR2_2', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('RWR3_i', '0||No|[]|<P></P>');
        Observer.Expect('RWR3_1', 'rpt>ok|1|T|No|[x]|<P>x</P>');
        Observer.Expect('RWR3_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_EmptyStringFromReplaceWith_XmlTextEmptyStringAttributeThenChild()
    // CLAIM: ReplaceNodes with an XmlText, with the empty string and with an attribute on an element whose only child was replaced with the empty string, then a child element added and removed.
    begin
        Cells.Cell(Observer, 'RWR4', 'RW', 'rpx;rt');
        Cells.Cell(Observer, 'RWR5', 'RW', 'rpe;a1;r1');
        Cells.Cell(Observer, 'RWR6', 'RW', 'rpa;a1;r1');
        Observer.Expect('RWR4_i', '0||No|[]|<P></P>');
        Observer.Expect('RWR4_1', 'rpx>ok|1|T|No|[x]|<P>x</P>');
        Observer.Expect('RWR4_2', 'rt>ok|0||Yes|[]|<P />');
        Observer.Expect('RWR5_i', '0||No|[]|<P></P>');
        Observer.Expect('RWR5_1', 'rpe>ok|0||No|[]|<P></P>');
        Observer.Expect('RWR5_2', 'a1>ok|1|E|No|[]|<P>\r\n  <c1 />\r\n</P>');
        Observer.Expect('RWR5_3', 'r1>ok|0||Yes|[]|<P />');
        Observer.Expect('RWR6_i', '0||No|[]|<P></P>');
        Observer.Expect('RWR6_1', 'rpa>ok|0||Yes|[]|<P k="v" />');
        Observer.Expect('RWR6_2', 'a1>ok|1|E|No|[]|<P k="v">\r\n  <c1 />\r\n</P>');
        Observer.Expect('RWR6_3', 'r1>ok|0||Yes|[]|<P k="v" />');
        Observer.Verify();
    end;
}

codeunit 72384 "LT Xml EmptyStr Attributes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT Xml EmptyStr Cells";

    [Test]
    procedure Element_AddAttribute_ElementWithAttributeNoChild()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element that has an attribute and never held the empty string, as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BA1', 'BA', 'afS');
        Cells.Cell(Observer, 'BA2', 'BA', 'afR');
        Cells.Cell(Observer, 'BA3', 'BA', 'adS');
        Cells.Cell(Observer, 'BA4', 'BA', 'adR');
        Cells.Cell(Observer, 'BA5', 'BA', 'wrap;aaS');
        Cells.Cell(Observer, 'BA6', 'BA', 'wrap;aaR');
        Observer.Expect('BA1_i', '0||Yes|[]|<a k="v" />');
        Observer.Expect('BA1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||Yes|[]|<a k="v" />');
        Observer.Expect('BA2_i', '0||Yes|[]|<a k="v" />');
        Observer.Expect('BA2_1', 'afR>ret=No|0||Yes|[]|<a k="v" />');
        Observer.Expect('BA3_i', '0||Yes|[]|<a k="v" />');
        Observer.Expect('BA3_1', 'adS>ok|0||Yes|[]|<a k="v" k2="v2" />');
        Observer.Expect('BA4_i', '0||Yes|[]|<a k="v" />');
        Observer.Expect('BA4_1', 'adR>ret=Yes|0||Yes|[]|<a k="v" k2="v2" />');
        Observer.Expect('BA5_i', '0||Yes|[]|<a k="v" />');
        Observer.Expect('BA5_1', 'wrap>ok|0||Yes|[]|<a k="v" />|R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Expect('BA5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||Yes|[]|<a k="v" />|R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Expect('BA6_i', '0||Yes|[]|<a k="v" />');
        Observer.Expect('BA6_1', 'wrap>ok|0||Yes|[]|<a k="v" />|R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Expect('BA6_2', 'aaR>ret=No|0||Yes|[]|<a k="v" />|R=<R>\r\n  <a k="v" />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAttribute_EmptyStringFromCreate()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element made by Create(Name, Ns, attribute, ''), as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BB1', 'BB', 'afS');
        Cells.Cell(Observer, 'BB2', 'BB', 'afR');
        Cells.Cell(Observer, 'BB3', 'BB', 'adS');
        Cells.Cell(Observer, 'BB4', 'BB', 'adR');
        Cells.Cell(Observer, 'BB5', 'BB', 'wrap;aaS');
        Cells.Cell(Observer, 'BB6', 'BB', 'wrap;aaR');
        Observer.Expect('BB1_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BB1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||No|[]|<a k="v"></a>');
        Observer.Expect('BB2_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BB2_1', 'afR>ret=No|0||No|[]|<a k="v"></a>');
        Observer.Expect('BB3_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BB3_1', 'adS>ok|0||No|[]|<a k="v" k2="v2"></a>');
        Observer.Expect('BB4_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BB4_1', 'adR>ret=Yes|0||No|[]|<a k="v" k2="v2"></a>');
        Observer.Expect('BB5_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BB5_1', 'wrap>ok|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BB5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BB6_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BB6_1', 'wrap>ok|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BB6_2', 'aaR>ret=No|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAttribute_EmptyStringFromAdd()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element with an attribute that got the empty string from Add, as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BC1', 'BC', 'afS');
        Cells.Cell(Observer, 'BC2', 'BC', 'afR');
        Cells.Cell(Observer, 'BC3', 'BC', 'adS');
        Cells.Cell(Observer, 'BC4', 'BC', 'adR');
        Cells.Cell(Observer, 'BC5', 'BC', 'wrap;aaS');
        Cells.Cell(Observer, 'BC6', 'BC', 'wrap;aaR');
        Observer.Expect('BC1_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BC1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||No|[]|<a k="v"></a>');
        Observer.Expect('BC2_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BC2_1', 'afR>ret=No|0||No|[]|<a k="v"></a>');
        Observer.Expect('BC3_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BC3_1', 'adS>ok|0||No|[]|<a k="v" k2="v2"></a>');
        Observer.Expect('BC4_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BC4_1', 'adR>ret=Yes|0||No|[]|<a k="v" k2="v2"></a>');
        Observer.Expect('BC5_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BC5_1', 'wrap>ok|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BC5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BC6_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BC6_1', 'wrap>ok|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BC6_2', 'aaR>ret=No|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAttribute_EmptyStringFromAddFirst()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element with an attribute that got the empty string from AddFirst, as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BD1', 'BD', 'afS');
        Cells.Cell(Observer, 'BD2', 'BD', 'afR');
        Cells.Cell(Observer, 'BD3', 'BD', 'adS');
        Cells.Cell(Observer, 'BD4', 'BD', 'adR');
        Cells.Cell(Observer, 'BD5', 'BD', 'wrap;aaS');
        Cells.Cell(Observer, 'BD6', 'BD', 'wrap;aaR');
        Observer.Expect('BD1_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BD1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||No|[]|<a k="v"></a>');
        Observer.Expect('BD2_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BD2_1', 'afR>ret=No|0||No|[]|<a k="v"></a>');
        Observer.Expect('BD3_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BD3_1', 'adS>ok|0||No|[]|<a k="v" k2="v2"></a>');
        Observer.Expect('BD4_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BD4_1', 'adR>ret=Yes|0||No|[]|<a k="v" k2="v2"></a>');
        Observer.Expect('BD5_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BD5_1', 'wrap>ok|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BD5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BD6_i', '0||No|[]|<a k="v"></a>');
        Observer.Expect('BD6_1', 'wrap>ok|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Expect('BD6_2', 'aaR>ret=No|0||No|[]|<a k="v"></a>|R=<R>\r\n  <a k="v"></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAttribute_ElementWithTextChild()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element made by Create(Name, Ns, attribute, 'x'), as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BE1', 'BE', 'afS');
        Cells.Cell(Observer, 'BE2', 'BE', 'afR');
        Cells.Cell(Observer, 'BE3', 'BE', 'adS');
        Cells.Cell(Observer, 'BE4', 'BE', 'adR');
        Cells.Cell(Observer, 'BE5', 'BE', 'wrap;aaS');
        Cells.Cell(Observer, 'BE6', 'BE', 'wrap;aaR');
        Observer.Expect('BE1_i', '1|T|No|[x]|<a k="v">x</a>');
        Observer.Expect('BE1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|No|[x]|<a k="v">x</a>');
        Observer.Expect('BE2_i', '1|T|No|[x]|<a k="v">x</a>');
        Observer.Expect('BE2_1', 'afR>ret=No|1|T|No|[x]|<a k="v">x</a>');
        Observer.Expect('BE3_i', '1|T|No|[x]|<a k="v">x</a>');
        Observer.Expect('BE3_1', 'adS>ok|1|T|No|[x]|<a k="v" k2="v2">x</a>');
        Observer.Expect('BE4_i', '1|T|No|[x]|<a k="v">x</a>');
        Observer.Expect('BE4_1', 'adR>ret=Yes|1|T|No|[x]|<a k="v" k2="v2">x</a>');
        Observer.Expect('BE5_i', '1|T|No|[x]|<a k="v">x</a>');
        Observer.Expect('BE5_1', 'wrap>ok|1|T|No|[x]|<a k="v">x</a>|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('BE5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|T|No|[x]|<a k="v">x</a>|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('BE6_i', '1|T|No|[x]|<a k="v">x</a>');
        Observer.Expect('BE6_1', 'wrap>ok|1|T|No|[x]|<a k="v">x</a>|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Expect('BE6_2', 'aaR>ret=No|1|T|No|[x]|<a k="v">x</a>|R=<R>\r\n  <a k="v">x</a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAttribute_NoAttributeNoChild()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element made by Create(Name) without attribute, as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BN1', 'BN', 'afS');
        Cells.Cell(Observer, 'BN2', 'BN', 'afR');
        Cells.Cell(Observer, 'BN3', 'BN', 'adS');
        Cells.Cell(Observer, 'BN4', 'BN', 'adR');
        Cells.Cell(Observer, 'BN5', 'BN', 'wrap;aaS');
        Cells.Cell(Observer, 'BN6', 'BN', 'wrap;aaR');
        Observer.Expect('BN1_i', '0||Yes|[]|<a />');
        Observer.Expect('BN1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||Yes|[]|<a />');
        Observer.Expect('BN2_i', '0||Yes|[]|<a />');
        Observer.Expect('BN2_1', 'afR>ret=No|0||Yes|[]|<a />');
        Observer.Expect('BN3_i', '0||Yes|[]|<a />');
        Observer.Expect('BN3_1', 'adS>ok|0||Yes|[]|<a k2="v2" />');
        Observer.Expect('BN4_i', '0||Yes|[]|<a />');
        Observer.Expect('BN4_1', 'adR>ret=Yes|0||Yes|[]|<a k2="v2" />');
        Observer.Expect('BN5_i', '0||Yes|[]|<a />');
        Observer.Expect('BN5_1', 'wrap>ok|0||Yes|[]|<a />|R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('BN5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||Yes|[]|<a />|R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('BN6_i', '0||Yes|[]|<a />');
        Observer.Expect('BN6_1', 'wrap>ok|0||Yes|[]|<a />|R=<R>\r\n  <a />\r\n</R>');
        Observer.Expect('BN6_2', 'aaR>ret=No|0||Yes|[]|<a />|R=<R>\r\n  <a />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAttribute_NoAttributeEmptyStringFromCreate()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element made by Create(Name, Ns, '') without attribute, as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BF1', 'BF', 'afS');
        Cells.Cell(Observer, 'BF2', 'BF', 'afR');
        Cells.Cell(Observer, 'BF3', 'BF', 'adS');
        Cells.Cell(Observer, 'BF4', 'BF', 'adR');
        Cells.Cell(Observer, 'BF5', 'BF', 'wrap;aaS');
        Cells.Cell(Observer, 'BF6', 'BF', 'wrap;aaR');
        Observer.Expect('BF1_i', '0||No|[]|<a></a>');
        Observer.Expect('BF1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||No|[]|<a></a>');
        Observer.Expect('BF2_i', '0||No|[]|<a></a>');
        Observer.Expect('BF2_1', 'afR>ret=No|0||No|[]|<a></a>');
        Observer.Expect('BF3_i', '0||No|[]|<a></a>');
        Observer.Expect('BF3_1', 'adS>ok|0||No|[]|<a k2="v2"></a>');
        Observer.Expect('BF4_i', '0||No|[]|<a></a>');
        Observer.Expect('BF4_1', 'adR>ret=Yes|0||No|[]|<a k2="v2"></a>');
        Observer.Expect('BF5_i', '0||No|[]|<a></a>');
        Observer.Expect('BF5_1', 'wrap>ok|0||No|[]|<a></a>|R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('BF5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|0||No|[]|<a></a>|R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('BF6_i', '0||No|[]|<a></a>');
        Observer.Expect('BF6_1', 'wrap>ok|0||No|[]|<a></a>|R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Expect('BF6_2', 'aaR>ret=No|0||No|[]|<a></a>|R=<R>\r\n  <a></a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAttribute_NoAttributeElementChild()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element without attribute that has a child element, as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BG1', 'BG', 'afS');
        Cells.Cell(Observer, 'BG2', 'BG', 'afR');
        Cells.Cell(Observer, 'BG3', 'BG', 'adS');
        Cells.Cell(Observer, 'BG4', 'BG', 'adR');
        Cells.Cell(Observer, 'BG5', 'BG', 'wrap;aaS');
        Cells.Cell(Observer, 'BG6', 'BG', 'wrap;aaR');
        Observer.Expect('BG1_i', '1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG2_i', '1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG2_1', 'afR>ret=No|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG3_i', '1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG3_1', 'adS>ok|1|E|No|[]|<a k2="v2">\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG4_i', '1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG4_1', 'adR>ret=Yes|1|E|No|[]|<a k2="v2">\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG5_i', '1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG5_1', 'wrap>ok|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>|R=<R>\r\n  <a>\r\n    <c1 />\r\n  </a>\r\n</R>');
        Observer.Expect('BG5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>|R=<R>\r\n  <a>\r\n    <c1 />\r\n  </a>\r\n</R>');
        Observer.Expect('BG6_i', '1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('BG6_1', 'wrap>ok|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>|R=<R>\r\n  <a>\r\n    <c1 />\r\n  </a>\r\n</R>');
        Observer.Expect('BG6_2', 'aaR>ret=No|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>|R=<R>\r\n  <a>\r\n    <c1 />\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_AddAttribute_AttributeElementChild()
    // CLAIM: AddFirst, Add and AddAfterSelf of an attribute on an element with an attribute and a child element, as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'BH1', 'BH', 'afS');
        Cells.Cell(Observer, 'BH2', 'BH', 'afR');
        Cells.Cell(Observer, 'BH3', 'BH', 'adS');
        Cells.Cell(Observer, 'BH4', 'BH', 'adR');
        Cells.Cell(Observer, 'BH5', 'BH', 'wrap;aaS');
        Cells.Cell(Observer, 'BH6', 'BH', 'wrap;aaR');
        Observer.Expect('BH1_i', '1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH1_1', 'afS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH2_i', '1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH2_1', 'afR>ret=No|1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH3_i', '1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH3_1', 'adS>ok|1|E|No|[]|<a k="v" k2="v2">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH4_i', '1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH4_1', 'adR>ret=Yes|1|E|No|[]|<a k="v" k2="v2">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH5_i', '1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH5_1', 'wrap>ok|1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>|R=<R>\r\n  <a k="v">\r\n    <c0 />\r\n  </a>\r\n</R>');
        Observer.Expect('BH5_2', 'aaS>ERR Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>|R=<R>\r\n  <a k="v">\r\n    <c0 />\r\n  </a>\r\n</R>');
        Observer.Expect('BH6_i', '1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>');
        Observer.Expect('BH6_1', 'wrap>ok|1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>|R=<R>\r\n  <a k="v">\r\n    <c0 />\r\n  </a>\r\n</R>');
        Observer.Expect('BH6_2', 'aaR>ret=No|1|E|No|[]|<a k="v">\r\n  <c0 />\r\n</a>|R=<R>\r\n  <a k="v">\r\n    <c0 />\r\n  </a>\r\n</R>');
        Observer.Verify();
    end;
}

codeunit 72385 "LT Xml EmptyStr Lone"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT Xml EmptyStr Cells";

    [Test]
    procedure Element_RemoveAndAddSelf_CreateNameOnly()
    // CLAIM: Remove, Add(P) and AddFirst(P) on a lone element made by Create(Name), as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'LA1', 'LA', 'rmS');
        Cells.Cell(Observer, 'LA2', 'LA', 'rmR');
        Cells.Cell(Observer, 'LA3', 'LA', 'seS');
        Cells.Cell(Observer, 'LA4', 'LA', 'seR');
        Cells.Cell(Observer, 'LA5', 'LA', 'sfS');
        Cells.Cell(Observer, 'LA6', 'LA', 'sfR');
        Observer.Expect('LA1_i', '0||Yes|[]|<a />');
        Observer.Expect('LA1_1', 'rmS>ERR The requested operation cannot be performed in this context.|0||Yes|[]|<a />');
        Observer.Expect('LA2_i', '0||Yes|[]|<a />');
        Observer.Expect('LA2_1', 'rmR>ret=No|0||Yes|[]|<a />');
        Observer.Expect('LA3_i', '0||Yes|[]|<a />');
        Observer.Expect('LA3_1', 'seS>ok|1|E|No|[]|<a>\r\n  <a />\r\n</a>');
        Observer.Expect('LA4_i', '0||Yes|[]|<a />');
        Observer.Expect('LA4_1', 'seR>ret=Yes|1|E|No|[]|<a>\r\n  <a />\r\n</a>');
        Observer.Expect('LA5_i', '0||Yes|[]|<a />');
        Observer.Expect('LA5_1', 'sfS>ok|1|E|No|[]|<a>\r\n  <a />\r\n</a>');
        Observer.Expect('LA6_i', '0||Yes|[]|<a />');
        Observer.Expect('LA6_1', 'sfR>ret=Yes|1|E|No|[]|<a>\r\n  <a />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_RemoveAndAddSelf_EmptyStringFromCreate()
    // CLAIM: Remove, Add(P) and AddFirst(P) on a lone element made by Create(Name, Ns, ''), as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'LB1', 'LB', 'rmS');
        Cells.Cell(Observer, 'LB2', 'LB', 'rmR');
        Cells.Cell(Observer, 'LB3', 'LB', 'seS');
        Cells.Cell(Observer, 'LB4', 'LB', 'seR');
        Cells.Cell(Observer, 'LB5', 'LB', 'sfS');
        Cells.Cell(Observer, 'LB6', 'LB', 'sfR');
        Observer.Expect('LB1_i', '0||No|[]|<a></a>');
        Observer.Expect('LB1_1', 'rmS>ERR The requested operation cannot be performed in this context.|0||No|[]|<a></a>');
        Observer.Expect('LB2_i', '0||No|[]|<a></a>');
        Observer.Expect('LB2_1', 'rmR>ret=No|0||No|[]|<a></a>');
        Observer.Expect('LB3_i', '0||No|[]|<a></a>');
        Observer.Expect('LB3_1', 'seS>ok|1|E|No|[]|<a>\r\n  <a></a>\r\n</a>');
        Observer.Expect('LB4_i', '0||No|[]|<a></a>');
        Observer.Expect('LB4_1', 'seR>ret=Yes|1|E|No|[]|<a>\r\n  <a></a>\r\n</a>');
        Observer.Expect('LB5_i', '0||No|[]|<a></a>');
        Observer.Expect('LB5_1', 'sfS>ok|1|E|No|[]|<a>\r\n  <a></a>\r\n</a>');
        Observer.Expect('LB6_i', '0||No|[]|<a></a>');
        Observer.Expect('LB6_1', 'sfR>ret=Yes|1|E|No|[]|<a>\r\n  <a></a>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_RemoveAndAddSelf_EmptyStringFromAdd()
    // CLAIM: Remove, Add(P) and AddFirst(P) on a lone element that got the empty string from Add, as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'LC1', 'LC', 'rmS');
        Cells.Cell(Observer, 'LC2', 'LC', 'rmR');
        Cells.Cell(Observer, 'LC3', 'LC', 'seS');
        Cells.Cell(Observer, 'LC4', 'LC', 'seR');
        Cells.Cell(Observer, 'LC5', 'LC', 'sfS');
        Cells.Cell(Observer, 'LC6', 'LC', 'sfR');
        Observer.Expect('LC1_i', '0||No|[]|<a></a>');
        Observer.Expect('LC1_1', 'rmS>ERR The requested operation cannot be performed in this context.|0||No|[]|<a></a>');
        Observer.Expect('LC2_i', '0||No|[]|<a></a>');
        Observer.Expect('LC2_1', 'rmR>ret=No|0||No|[]|<a></a>');
        Observer.Expect('LC3_i', '0||No|[]|<a></a>');
        Observer.Expect('LC3_1', 'seS>ok|1|E|No|[]|<a>\r\n  <a></a>\r\n</a>');
        Observer.Expect('LC4_i', '0||No|[]|<a></a>');
        Observer.Expect('LC4_1', 'seR>ret=Yes|1|E|No|[]|<a>\r\n  <a></a>\r\n</a>');
        Observer.Expect('LC5_i', '0||No|[]|<a></a>');
        Observer.Expect('LC5_1', 'sfS>ok|1|E|No|[]|<a>\r\n  <a></a>\r\n</a>');
        Observer.Expect('LC6_i', '0||No|[]|<a></a>');
        Observer.Expect('LC6_1', 'sfR>ret=Yes|1|E|No|[]|<a>\r\n  <a></a>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_RemoveAndAddSelf_ElementWithTextChild()
    // CLAIM: Remove, Add(P) and AddFirst(P) on a lone element made by Create(Name, Ns, 'x'), as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'LD1', 'LD', 'rmS');
        Cells.Cell(Observer, 'LD2', 'LD', 'rmR');
        Cells.Cell(Observer, 'LD3', 'LD', 'seS');
        Cells.Cell(Observer, 'LD4', 'LD', 'seR');
        Cells.Cell(Observer, 'LD5', 'LD', 'sfS');
        Cells.Cell(Observer, 'LD6', 'LD', 'sfR');
        Observer.Expect('LD1_i', '1|T|No|[x]|<a>x</a>');
        Observer.Expect('LD1_1', 'rmS>ERR The requested operation cannot be performed in this context.|1|T|No|[x]|<a>x</a>');
        Observer.Expect('LD2_i', '1|T|No|[x]|<a>x</a>');
        Observer.Expect('LD2_1', 'rmR>ret=No|1|T|No|[x]|<a>x</a>');
        Observer.Expect('LD3_i', '1|T|No|[x]|<a>x</a>');
        Observer.Expect('LD3_1', 'seS>ok|2|TE|No|[xx]|<a>x<a>x</a></a>');
        Observer.Expect('LD4_i', '1|T|No|[x]|<a>x</a>');
        Observer.Expect('LD4_1', 'seR>ret=Yes|2|TE|No|[xx]|<a>x<a>x</a></a>');
        Observer.Expect('LD5_i', '1|T|No|[x]|<a>x</a>');
        Observer.Expect('LD5_1', 'sfS>ok|2|ET|No|[xx]|<a>\r\n  <a>x</a>x</a>');
        Observer.Expect('LD6_i', '1|T|No|[x]|<a>x</a>');
        Observer.Expect('LD6_1', 'sfR>ret=Yes|2|ET|No|[xx]|<a>\r\n  <a>x</a>x</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Element_RemoveAndAddSelf_CreateNameAndNamespace()
    // CLAIM: Remove, Add(P) and AddFirst(P) on a lone element made by Create(Name, Ns), as a statement and with the return value used.
    begin
        Cells.Cell(Observer, 'LE1', 'LE', 'rmS');
        Cells.Cell(Observer, 'LE2', 'LE', 'rmR');
        Cells.Cell(Observer, 'LE3', 'LE', 'seS');
        Cells.Cell(Observer, 'LE4', 'LE', 'seR');
        Cells.Cell(Observer, 'LE5', 'LE', 'sfS');
        Cells.Cell(Observer, 'LE6', 'LE', 'sfR');
        Observer.Expect('LE1_i', '0||Yes|[]|<a />');
        Observer.Expect('LE1_1', 'rmS>ERR The requested operation cannot be performed in this context.|0||Yes|[]|<a />');
        Observer.Expect('LE2_i', '0||Yes|[]|<a />');
        Observer.Expect('LE2_1', 'rmR>ret=No|0||Yes|[]|<a />');
        Observer.Expect('LE3_i', '0||Yes|[]|<a />');
        Observer.Expect('LE3_1', 'seS>ok|1|E|No|[]|<a>\r\n  <a />\r\n</a>');
        Observer.Expect('LE4_i', '0||Yes|[]|<a />');
        Observer.Expect('LE4_1', 'seR>ret=Yes|1|E|No|[]|<a>\r\n  <a />\r\n</a>');
        Observer.Expect('LE5_i', '0||Yes|[]|<a />');
        Observer.Expect('LE5_1', 'sfS>ok|1|E|No|[]|<a>\r\n  <a />\r\n</a>');
        Observer.Expect('LE6_i', '0||Yes|[]|<a />');
        Observer.Expect('LE6_1', 'sfR>ret=Yes|1|E|No|[]|<a>\r\n  <a />\r\n</a>');
        Observer.Verify();
    end;
}

codeunit 72386 "LT Xml EmptyStr Parsed"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT Xml EmptyStr Cells";

    [Test]
    procedure Element_ReplaceNodes_ParsedEndTag()
    // CLAIM: ReplaceNodes with an attribute, an element, a text, an XmlText and the empty string on a read <a></a>, then the removal of the new node, or an element added and removed.
    begin
        Cells.Cell(Observer, 'PD1', 'PD', 'rpa;ra');
        Cells.Cell(Observer, 'PD2', 'PD', 'rpb;r1');
        Cells.Cell(Observer, 'PD3', 'PD', 'rpt;rt');
        Cells.Cell(Observer, 'PD4', 'PD', 'rpx;rt');
        Cells.Cell(Observer, 'PD5', 'PD', 'rpe;a1;r1');
        Cells.Cell(Observer, 'PD6', 'PD', 'rpa;a1;r1');
        Observer.Expect('PD1_i', '0||No|[]|<a></a>');
        Observer.Expect('PD1_1', 'rpa>ok|0||Yes|[]|<a k="v" />');
        Observer.Expect('PD1_2', 'ra>ok|0||Yes|[]|<a />');
        Observer.Expect('PD2_i', '0||No|[]|<a></a>');
        Observer.Expect('PD2_1', 'rpb>ok|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('PD2_2', 'r1>ok|0||Yes|[]|<a />');
        Observer.Expect('PD3_i', '0||No|[]|<a></a>');
        Observer.Expect('PD3_1', 'rpt>ok|1|T|No|[x]|<a>x</a>');
        Observer.Expect('PD3_2', 'rt>ok|0||Yes|[]|<a />');
        Observer.Expect('PD4_i', '0||No|[]|<a></a>');
        Observer.Expect('PD4_1', 'rpx>ok|1|T|No|[x]|<a>x</a>');
        Observer.Expect('PD4_2', 'rt>ok|0||Yes|[]|<a />');
        Observer.Expect('PD5_i', '0||No|[]|<a></a>');
        Observer.Expect('PD5_1', 'rpe>ok|0||No|[]|<a></a>');
        Observer.Expect('PD5_2', 'a1>ok|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('PD5_3', 'r1>ok|0||Yes|[]|<a />');
        Observer.Expect('PD6_i', '0||No|[]|<a></a>');
        Observer.Expect('PD6_1', 'rpa>ok|0||Yes|[]|<a k="v" />');
        Observer.Expect('PD6_2', 'a1>ok|1|E|No|[]|<a k="v">\r\n  <c1 />\r\n</a>');
        Observer.Expect('PD6_3', 'r1>ok|0||Yes|[]|<a k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_ParsedSelfClosing()
    // CLAIM: ReplaceNodes with an attribute, an element, a text, an XmlText and the empty string on a read <a/>, then the removal of the new node, or an element added and removed.
    begin
        Cells.Cell(Observer, 'PS1', 'PS', 'rpa;ra');
        Cells.Cell(Observer, 'PS2', 'PS', 'rpb;r1');
        Cells.Cell(Observer, 'PS3', 'PS', 'rpt;rt');
        Cells.Cell(Observer, 'PS4', 'PS', 'rpx;rt');
        Cells.Cell(Observer, 'PS5', 'PS', 'rpe;a1;r1');
        Cells.Cell(Observer, 'PS6', 'PS', 'rpa;a1;r1');
        Observer.Expect('PS1_i', '0||Yes|[]|<a />');
        Observer.Expect('PS1_1', 'rpa>ok|0||Yes|[]|<a k="v" />');
        Observer.Expect('PS1_2', 'ra>ok|0||Yes|[]|<a />');
        Observer.Expect('PS2_i', '0||Yes|[]|<a />');
        Observer.Expect('PS2_1', 'rpb>ok|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('PS2_2', 'r1>ok|0||Yes|[]|<a />');
        Observer.Expect('PS3_i', '0||Yes|[]|<a />');
        Observer.Expect('PS3_1', 'rpt>ok|1|T|No|[x]|<a>x</a>');
        Observer.Expect('PS3_2', 'rt>ok|0||Yes|[]|<a />');
        Observer.Expect('PS4_i', '0||Yes|[]|<a />');
        Observer.Expect('PS4_1', 'rpx>ok|1|T|No|[x]|<a>x</a>');
        Observer.Expect('PS4_2', 'rt>ok|0||Yes|[]|<a />');
        Observer.Expect('PS5_i', '0||Yes|[]|<a />');
        Observer.Expect('PS5_1', 'rpe>ok|0||No|[]|<a></a>');
        Observer.Expect('PS5_2', 'a1>ok|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('PS5_3', 'r1>ok|0||Yes|[]|<a />');
        Observer.Expect('PS6_i', '0||Yes|[]|<a />');
        Observer.Expect('PS6_1', 'rpa>ok|0||Yes|[]|<a k="v" />');
        Observer.Expect('PS6_2', 'a1>ok|1|E|No|[]|<a k="v">\r\n  <c1 />\r\n</a>');
        Observer.Expect('PS6_3', 'r1>ok|0||Yes|[]|<a k="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Element_ReplaceNodes_ParsedWithChild()
    // CLAIM: ReplaceNodes with an attribute, an element, a text, an XmlText and the empty string on a read <a><x/></a>, then the removal of the new node, or an element added and removed.
    begin
        Cells.Cell(Observer, 'PX1', 'PX', 'rpa;ra');
        Cells.Cell(Observer, 'PX2', 'PX', 'rpb;r1');
        Cells.Cell(Observer, 'PX3', 'PX', 'rpt;rt');
        Cells.Cell(Observer, 'PX4', 'PX', 'rpx;rt');
        Cells.Cell(Observer, 'PX5', 'PX', 'rpe;a1;r1');
        Cells.Cell(Observer, 'PX6', 'PX', 'rpa;a1;r1');
        Observer.Expect('PX1_i', '1|E|No|[]|<a>\r\n  <x />\r\n</a>');
        Observer.Expect('PX1_1', 'rpa>ok|0||Yes|[]|<a k="v" />');
        Observer.Expect('PX1_2', 'ra>ok|0||Yes|[]|<a />');
        Observer.Expect('PX2_i', '1|E|No|[]|<a>\r\n  <x />\r\n</a>');
        Observer.Expect('PX2_1', 'rpb>ok|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('PX2_2', 'r1>ok|0||Yes|[]|<a />');
        Observer.Expect('PX3_i', '1|E|No|[]|<a>\r\n  <x />\r\n</a>');
        Observer.Expect('PX3_1', 'rpt>ok|1|T|No|[x]|<a>x</a>');
        Observer.Expect('PX3_2', 'rt>ok|0||Yes|[]|<a />');
        Observer.Expect('PX4_i', '1|E|No|[]|<a>\r\n  <x />\r\n</a>');
        Observer.Expect('PX4_1', 'rpx>ok|1|T|No|[x]|<a>x</a>');
        Observer.Expect('PX4_2', 'rt>ok|0||Yes|[]|<a />');
        Observer.Expect('PX5_i', '1|E|No|[]|<a>\r\n  <x />\r\n</a>');
        Observer.Expect('PX5_1', 'rpe>ok|0||No|[]|<a></a>');
        Observer.Expect('PX5_2', 'a1>ok|1|E|No|[]|<a>\r\n  <c1 />\r\n</a>');
        Observer.Expect('PX5_3', 'r1>ok|0||Yes|[]|<a />');
        Observer.Expect('PX6_i', '1|E|No|[]|<a>\r\n  <x />\r\n</a>');
        Observer.Expect('PX6_1', 'rpa>ok|0||Yes|[]|<a k="v" />');
        Observer.Expect('PX6_2', 'a1>ok|1|E|No|[]|<a k="v">\r\n  <c1 />\r\n</a>');
        Observer.Expect('PX6_3', 'r1>ok|0||Yes|[]|<a k="v" />');
        Observer.Verify();
    end;
}
