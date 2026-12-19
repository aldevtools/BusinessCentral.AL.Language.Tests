// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced (the three gave the same value for every cell).
// Facts: an empty string given to an XmlElement (Create, Add, AddFirst, ReplaceNodes, AddAfterSelf, AddBeforeSelf, ReplaceWith) adds no child node; an element that ends without a child node holds the empty string (written <P></P>, IsEmpty No); RemoveNodes clears that; strings given one after the other in one call make one text node; <a></a> read from text answers IsEmpty No at any depth
// BC versions: 27, 28, 29
//
// Cells (name = c<N>, then c<N>+z after a child element z was added): per cell the value is
// <child count>|<child node types E element, T text, D CDATA>|<IsEmpty>|[<InnerText>]|<WriteTo>. c1 to c23 Create, c30 to c43 Add, c50 to c56 AddFirst,
// c60 to c69 ReplaceNodes, c70 to c79 sibling operations of an element x in R (value of R), c80 to c99 states and copies, c100 to c109 XmlDocument.

codeunit 69996 "LT PnA Xml Empty Text"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";


    [TryFunction]
    local procedure Build(Op: Integer; var P: XmlElement; var R: XmlElement; var D: XmlDocument)
    var
        Attr: XmlAttribute;
        C: XmlElement;
        C2: XmlElement;
        X: XmlElement;
        N: XmlNode;
        EmptyVar: Text;
        EmptyCode: Code[10];
    begin
        Attr := XmlAttribute.Create('k', 'v');
        C := XmlElement.Create('c');
        C2 := XmlElement.Create('d');
        case Op of
            1:
                P := XmlElement.Create('P', '', '');
            2:
                P := XmlElement.Create('P', 'urn:x', '');
            3:
                P := XmlElement.Create('P', '');
            4:
                P := XmlElement.Create('P', '', '', '');
            5:
                P := XmlElement.Create('P', '', 'a', '');
            6:
                P := XmlElement.Create('P', '', '', 'a');
            7:
                P := XmlElement.Create('P', '', 'a', '', 'b');
            8:
                P := XmlElement.Create('P', '', Attr, '');
            9:
                P := XmlElement.Create('P', '', '', Attr);
            10:
                P := XmlElement.Create('P', '', EmptyVar);
            11:
                P := XmlElement.Create('P', '', EmptyCode);
            12:
                P := XmlElement.Create('P', '', C, '');
            13:
                P := XmlElement.Create('P', '', '', C);
            14:
                P := XmlElement.Create('P', '', ' ');
            15:
                P := XmlElement.Create('P', '', XmlText.Create(''));
            16:
                P := XmlElement.Create('P', '', XmlCData.Create(''));
            17:
                P := XmlElement.Create('P', XmlText.Create('a'), '');
            18:
                P := XmlElement.Create('P', Attr, '');
            19:
                P := XmlElement.Create('P', C, '');
            20:
                P := XmlElement.Create('P', Attr);
            21:
                P := XmlElement.Create('P', 'urn:x', 'a');
            22:
                P := XmlElement.Create('P', 'urn:x', 'a', '');
            23:
                P := XmlElement.Create('P', '', '', '', Attr);
            110:
                P := XmlElement.Create('P', '', 'a', 'b');
            111:
                begin
                    P := XmlElement.Create('P');
                    P.AddFirst('a', 'b');
                end;
            112:
                begin
                    P := XmlElement.Create('P');
                    P.Add(C);
                    P.ReplaceNodes('a', 'b');
                end;
            113:
                P := XmlElement.Create('P', '', 'a', XmlText.Create('b'));
            114:
                P := XmlElement.Create('P', '', 'a', '', XmlText.Create('b'));
            115:
                begin
                    P := XmlElement.Create('P');
                    P.Add('a', 'b');
                end;
            116:
                begin
                    P := XmlElement.Create('P');
                    P.AddFirst('a', '', 'b');
                end;
            30:
                begin
                    P := XmlElement.Create('P');
                    P.Add('');
                end;
            31:
                begin
                    P := XmlElement.Create('P');
                    P.Add('', '');
                end;
            32:
                begin
                    P := XmlElement.Create('P');
                    P.Add('a', '');
                end;
            33:
                begin
                    P := XmlElement.Create('P');
                    P.Add('', 'a');
                end;
            34:
                begin
                    P := XmlElement.Create('P');
                    P.Add(EmptyVar);
                end;
            35:
                begin
                    P := XmlElement.Create('P');
                    P.Add(Attr, '');
                end;
            36:
                begin
                    P := XmlElement.Create('P', '', 'a');
                    P.Add('');
                end;
            37:
                begin
                    P := XmlElement.Create('P', '', 'a');
                    P.Add('', 'b');
                end;
            38:
                begin
                    P := XmlElement.Create('P');
                    P.Add(C);
                    P.Add('');
                end;
            39:
                begin
                    P := XmlElement.Create('P');
                    P.Add(XmlText.Create(''));
                end;
            40:
                begin
                    P := XmlElement.Create('P');
                    P.Add(XmlCData.Create(''));
                end;
            41:
                begin
                    P := XmlElement.Create('P');
                    P.Add(' ');
                end;
            42:
                begin
                    P := XmlElement.Create('P');
                    P.Add(EmptyCode);
                end;
            43:
                begin
                    P := XmlElement.Create('P');
                    P.Add('a');
                    P.Add(XmlText.Create(''));
                    P.Add('');
                end;
            50:
                begin
                    P := XmlElement.Create('P');
                    P.AddFirst('');
                end;
            51:
                begin
                    P := XmlElement.Create('P', '', 'a');
                    P.AddFirst('');
                end;
            52:
                begin
                    P := XmlElement.Create('P');
                    P.Add(C);
                    P.AddFirst('');
                end;
            53:
                begin
                    P := XmlElement.Create('P');
                    P.AddFirst('', '');
                end;
            54:
                begin
                    P := XmlElement.Create('P', '', 'a');
                    P.AddFirst('', 'b');
                end;
            55:
                begin
                    P := XmlElement.Create('P');
                    P.AddFirst(' ');
                end;
            56:
                begin
                    P := XmlElement.Create('P');
                    P.AddFirst(EmptyVar);
                end;
            60:
                begin
                    P := XmlElement.Create('P');
                    P.ReplaceNodes('');
                end;
            61:
                begin
                    P := XmlElement.Create('P', '', 'a');
                    P.ReplaceNodes('');
                end;
            62:
                begin
                    P := XmlElement.Create('P');
                    P.Add(C);
                    P.ReplaceNodes('');
                end;
            63:
                begin
                    P := XmlElement.Create('P', '', 'x');
                    P.ReplaceNodes('');
                end;
            64:
                begin
                    P := XmlElement.Create('P');
                    P.Add(C);
                    P.ReplaceNodes('', '');
                end;
            65:
                begin
                    P := XmlElement.Create('P');
                    P.Add(C);
                    P.ReplaceNodes('', 'z');
                end;
            66:
                begin
                    P := XmlElement.Create('P');
                    P.Add(C);
                    P.ReplaceNodes(' ');
                end;
            67:
                begin
                    P := XmlElement.Create('P', '', '');
                    P.Add('');
                end;
            68:
                begin
                    P := XmlElement.Create('P');
                    P.ReplaceNodes(EmptyVar);
                end;
            69:
                begin
                    P := XmlElement.Create('P');
                    P.Add(C);
                    P.ReplaceNodes('', C2);
                end;
            70 .. 79:
                begin
                    R := XmlElement.Create('R');
                    X := XmlElement.Create('x');
                    R.Add(X);
                    case Op of
                        70:
                            X.AddAfterSelf('');
                        71:
                            X.AddBeforeSelf('');
                        72:
                            X.ReplaceWith('');
                        73:
                            X.AddAfterSelf('', '');
                        74:
                            X.AddAfterSelf('', C2);
                        75:
                            X.AddAfterSelf(' ');
                        76:
                            X.ReplaceWith('', 'z');
                        77:
                            X.AddBeforeSelf('', C2);
                        78:
                            X.ReplaceWith('', C2);
                        79:
                            X.AddAfterSelf(EmptyVar);
                    end;
                end;
            80 .. 99:
                begin
                    R := XmlElement.Create('R');
                    X := XmlElement.Create('x');
                    case Op of
                        80:
                            begin
                                R.Add(X, XmlElement.Create('y'));
                                X.ReplaceWith('');
                            end;
                        81:
                            begin
                                R.Add('a', X);
                                X.AddAfterSelf('');
                            end;
                        82:
                            begin
                                R.Add(X);
                                X.Remove();
                            end;
                        83:
                            begin
                                R.Add(X);
                                R.RemoveNodes();
                            end;
                        84:
                            begin
                                R := XmlElement.Create('R', '', '');
                                R.RemoveNodes();
                            end;
                        85:
                            begin
                                P := XmlElement.Create('P', '', '');
                                R.Add(P);
                            end;
                        86:
                            begin
                                P := XmlElement.Create('P', '', '');
                                R.Add(P);
                                R.Add(P);
                            end;
                        87:
                            begin
                                P := XmlElement.Create('P', '', '');
                                R := P;
                                XmlDocument.ReadFrom('<q></q>', D);
                                D.GetRoot(X);
                                X.Add(P);
                                R := X;
                            end;
                        88:
                            begin
                                XmlDocument.ReadFrom('<q></q>', D);
                                D.GetRoot(R);
                                R.Add('');
                            end;
                        89:
                            begin
                                XmlDocument.ReadFrom('<q><a></a></q>', D);
                                D.GetRoot(R);
                                R.GetChildElements().Get(1, N);
                                X := N.AsXmlElement();
                                X.Add(' ');
                                R := X;
                            end;
                        90:
                            begin
                                XmlDocument.ReadFrom('<q><a></a></q>', D);
                                D.GetRoot(R);
                                R.GetChildElements().Get(1, N);
                                X := N.AsXmlElement();
                                X.RemoveNodes();
                                R := X;
                            end;
                        91:
                            begin
                                XmlDocument.ReadFrom('<q><a></a></q>', D);
                                D.GetRoot(R);
                                R.GetChildElements().Get(1, N);
                                X := N.AsXmlElement();
                                X.Add(XmlElement.Create('b'));
                                X.RemoveNodes();
                                R := X;
                            end;
                        92:
                            begin
                                XmlDocument.ReadFrom('<q><a></a></q>', D);
                                D.GetRoot(R);
                                R.GetChildElements().Get(1, N);
                                X := N.AsXmlElement();
                                R := XmlElement.Create('W');
                                R.Add(X);
                            end;
                        93:
                            begin
                                P := XmlElement.Create('P', '', '');
                                P.Add(XmlElement.Create('b'));
                                P.RemoveNodes();
                                R := P;
                            end;
                        94:
                            begin
                                P := XmlElement.Create('P', '', '');
                                R := XmlElement.Create('W');
                                R.Add(P);
                                R.GetChildElements().Get(1, N);
                                X := N.AsXmlElement();
                                R := X;
                            end;
                        95:
                            begin
                                XmlDocument.ReadFrom('<q><a x="1"></a></q>', D);
                                D.GetRoot(R);
                                R.GetChildElements().Get(1, N);
                                X := N.AsXmlElement();
                                R := X;
                            end;
                        96:
                            begin
                                XmlDocument.ReadFrom('<q><a xmlns="u"></a></q>', D);
                                D.GetRoot(R);
                                R.GetChildElements().Get(1, N);
                                X := N.AsXmlElement();
                                R := X;
                            end;
                        97:
                            begin
                                XmlDocument.ReadFrom('<q><p:a xmlns:p="u"></p:a></q>', D);
                                D.GetRoot(R);
                                R.GetChildElements().Get(1, N);
                                X := N.AsXmlElement();
                                R := X;
                            end;
                        98:
                            begin
                                XmlDocument.ReadFrom('<a x="1"></a>', D);
                                D.GetRoot(R);
                            end;
                        99:
                            begin
                                XmlDocument.ReadFrom('<p:a xmlns:p="u"></p:a>', D);
                                D.GetRoot(R);
                            end;
                    end;
                end;
            100 .. 109:
                begin
                    D := XmlDocument.Create();
                    case Op of
                        100:
                            D.Add('');
                        101:
                            D.AddFirst('');
                        102:
                            D.ReplaceNodes('');
                        103:
                            begin
                                D.Add(C);
                                D.Add('');
                            end;
                        104:
                            D.Add('', C);
                        105:
                            D.Add(C, '');
                        106:
                            begin
                                D.Add(C);
                                D.AddFirst('');
                            end;
                        107:
                            begin
                                D.Add(C);
                                D.ReplaceNodes('', C2);
                            end;
                        108:
                            D.Add(' ');
                        109:
                            D := XmlDocument.Create(C, '');
                    end;
                end;
        end;
    end;

    [TryFunction]
    local procedure DocText(D: XmlDocument; var T: Text)
    begin
        D.WriteTo(T);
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

    local procedure Report(Name: Text; E: XmlElement)
    var
        T: Text;
    begin
        E.WriteTo(T);
        Observer.Observe(Name, Format(E.GetChildNodes().Count()) + '|' + Types(E.GetChildNodes()) + '|' + Format(E.IsEmpty()) + '|[' + E.InnerText() + ']|' + T);
    end;

    local procedure Cell(Op: Integer)
    var
        P: XmlElement;
        R: XmlElement;
        D: XmlDocument;
        Name: Text;
        T: Text;
    begin
        Name := 'c' + Format(Op);
        if not Build(Op, P, R, D) then begin
            Observer.Observe(Name, 'ERR ' + GetLastErrorText());
            exit;
        end;
        if (Op >= 100) and (Op < 110) then begin
            if not DocText(D, T) then
                T := 'ERR ' + GetLastErrorText();
            Observer.Observe(Name, Format(D.GetChildNodes().Count()) + '|' + Types(D.GetChildNodes()) + '|' + T);
            exit;
        end;
        if (Op >= 70) and (Op < 110) then begin
            Report(Name, R);
            exit;
        end;
        Report(Name, P);
        P.Add(XmlElement.Create('z'));
        Report(Name + '+z', P);
    end;

    [Test]
    procedure Create1()
    begin
        Cell(1);
        Cell(2);
        Cell(3);
        Cell(4);
        Cell(5);
        Cell(6);
        Cell(7);
        Cell(8);
        Observer.Expect('c1', '0||No|[]|<P></P>');
        Observer.Expect('c1+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c2', '0||No|[]|<P xmlns="urn:x"></P>');
        Observer.Expect('c2+z', '1|E|No|[]|<P xmlns="urn:x">\r\n  <z xmlns="" />\r\n</P>');
        Observer.Expect('c3', '0||Yes|[]|<P />');
        Observer.Expect('c3+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c4', '0||No|[]|<P></P>');
        Observer.Expect('c4+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c5', '1|T|No|[a]|<P>a</P>');
        Observer.Expect('c5+z', '2|TE|No|[a]|<P>a<z /></P>');
        Observer.Expect('c6', '1|T|No|[a]|<P>a</P>');
        Observer.Expect('c6+z', '2|TE|No|[a]|<P>a<z /></P>');
        Observer.Expect('c7', '1|T|No|[ab]|<P>ab</P>');
        Observer.Expect('c7+z', '2|TE|No|[ab]|<P>ab<z /></P>');
        Observer.Expect('c8', '0||No|[]|<P k="v"></P>');
        Observer.Expect('c8+z', '1|E|No|[]|<P k="v">\r\n  <z />\r\n</P>');
        Observer.Verify();
    end;

    [Test]
    procedure Create2()
    begin
        Cell(9);
        Cell(10);
        Cell(11);
        Cell(12);
        Cell(13);
        Cell(14);
        Cell(15);
        Cell(16);
        Observer.Expect('c9', '0||No|[]|<P k="v"></P>');
        Observer.Expect('c9+z', '1|E|No|[]|<P k="v">\r\n  <z />\r\n</P>');
        Observer.Expect('c10', '0||No|[]|<P></P>');
        Observer.Expect('c10+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c11', '0||No|[]|<P></P>');
        Observer.Expect('c11+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c12', '1|E|No|[]|<P>\r\n  <c />\r\n</P>');
        Observer.Expect('c12+z', '2|EE|No|[]|<P>\r\n  <c />\r\n  <z />\r\n</P>');
        Observer.Expect('c13', '1|E|No|[]|<P>\r\n  <c />\r\n</P>');
        Observer.Expect('c13+z', '2|EE|No|[]|<P>\r\n  <c />\r\n  <z />\r\n</P>');
        Observer.Expect('c14', '1|T|No|[ ]|<P> </P>');
        Observer.Expect('c14+z', '2|TE|No|[ ]|<P> <z /></P>');
        Observer.Expect('c15', '1|T|No|[]|<P></P>');
        Observer.Expect('c15+z', '2|TE|No|[]|<P><z /></P>');
        Observer.Expect('c16', '1|D|No|[]|<P><![CDATA[]]></P>');
        Observer.Expect('c16+z', '2|DE|No|[]|<P><![CDATA[]]><z /></P>');
        Observer.Verify();
    end;

    [Test]
    procedure Create3()
    begin
        Cell(21);
        Cell(22);
        Cell(23);
        Observer.Expect('c21', '1|T|No|[a]|<P xmlns="urn:x">a</P>');
        Observer.Expect('c21+z', '2|TE|No|[a]|<P xmlns="urn:x">a<z xmlns="" /></P>');
        Observer.Expect('c22', '1|T|No|[a]|<P xmlns="urn:x">a</P>');
        Observer.Expect('c22+z', '2|TE|No|[a]|<P xmlns="urn:x">a<z xmlns="" /></P>');
        Observer.Expect('c23', '0||No|[]|<P k="v"></P>');
        Observer.Expect('c23+z', '1|E|No|[]|<P k="v">\r\n  <z />\r\n</P>');
        Observer.Verify();
    end;

    [Test]
    procedure Add1()
    begin
        Cell(30);
        Cell(31);
        Cell(32);
        Cell(33);
        Cell(34);
        Cell(35);
        Cell(36);
        Observer.Expect('c30', '0||No|[]|<P></P>');
        Observer.Expect('c30+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c31', '0||No|[]|<P></P>');
        Observer.Expect('c31+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c32', '1|T|No|[a]|<P>a</P>');
        Observer.Expect('c32+z', '2|TE|No|[a]|<P>a<z /></P>');
        Observer.Expect('c33', '1|T|No|[a]|<P>a</P>');
        Observer.Expect('c33+z', '2|TE|No|[a]|<P>a<z /></P>');
        Observer.Expect('c34', '0||No|[]|<P></P>');
        Observer.Expect('c34+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c35', '0||No|[]|<P k="v"></P>');
        Observer.Expect('c35+z', '1|E|No|[]|<P k="v">\r\n  <z />\r\n</P>');
        Observer.Expect('c36', '1|T|No|[a]|<P>a</P>');
        Observer.Expect('c36+z', '2|TE|No|[a]|<P>a<z /></P>');
        Observer.Verify();
    end;

    [Test]
    procedure Add2()
    begin
        Cell(37);
        Cell(38);
        Cell(39);
        Cell(40);
        Cell(41);
        Cell(42);
        Cell(43);
        Observer.Expect('c37', '1|T|No|[ab]|<P>ab</P>');
        Observer.Expect('c37+z', '2|TE|No|[ab]|<P>ab<z /></P>');
        Observer.Expect('c38', '1|E|No|[]|<P>\r\n  <c />\r\n</P>');
        Observer.Expect('c38+z', '2|EE|No|[]|<P>\r\n  <c />\r\n  <z />\r\n</P>');
        Observer.Expect('c39', '1|T|No|[]|<P></P>');
        Observer.Expect('c39+z', '2|TE|No|[]|<P><z /></P>');
        Observer.Expect('c40', '1|D|No|[]|<P><![CDATA[]]></P>');
        Observer.Expect('c40+z', '2|DE|No|[]|<P><![CDATA[]]><z /></P>');
        Observer.Expect('c41', '1|T|No|[ ]|<P> </P>');
        Observer.Expect('c41+z', '2|TE|No|[ ]|<P> <z /></P>');
        Observer.Expect('c42', '0||No|[]|<P></P>');
        Observer.Expect('c42+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c43', '2|TT|No|[a]|<P>a</P>');
        Observer.Expect('c43+z', '3|TTE|No|[a]|<P>a<z /></P>');
        Observer.Verify();
    end;

    [Test]
    procedure AddFirst()
    begin
        Cell(50);
        Cell(51);
        Cell(52);
        Cell(53);
        Cell(54);
        Cell(55);
        Cell(56);
        Observer.Expect('c50', '0||No|[]|<P></P>');
        Observer.Expect('c50+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c51', '1|T|No|[a]|<P>a</P>');
        Observer.Expect('c51+z', '2|TE|No|[a]|<P>a<z /></P>');
        Observer.Expect('c52', '1|E|No|[]|<P>\r\n  <c />\r\n</P>');
        Observer.Expect('c52+z', '2|EE|No|[]|<P>\r\n  <c />\r\n  <z />\r\n</P>');
        Observer.Expect('c53', '0||No|[]|<P></P>');
        Observer.Expect('c53+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c54', '2|TT|No|[ba]|<P>ba</P>');
        Observer.Expect('c54+z', '3|TTE|No|[ba]|<P>ba<z /></P>');
        Observer.Expect('c55', '1|T|No|[ ]|<P> </P>');
        Observer.Expect('c55+z', '2|TE|No|[ ]|<P> <z /></P>');
        Observer.Expect('c56', '0||No|[]|<P></P>');
        Observer.Expect('c56+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Verify();
    end;

    [Test]
    procedure Replace1()
    begin
        Cell(60);
        Cell(61);
        Cell(62);
        Cell(63);
        Cell(64);
        Cell(65);
        Observer.Expect('c60', '0||No|[]|<P></P>');
        Observer.Expect('c60+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c61', '0||No|[]|<P></P>');
        Observer.Expect('c61+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c62', '0||No|[]|<P></P>');
        Observer.Expect('c62+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c63', '0||No|[]|<P></P>');
        Observer.Expect('c63+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c64', '0||No|[]|<P></P>');
        Observer.Expect('c64+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c65', '1|T|No|[z]|<P>z</P>');
        Observer.Expect('c65+z', '2|TE|No|[z]|<P>z<z /></P>');
        Observer.Verify();
    end;

    [Test]
    procedure Replace2()
    begin
        Cell(66);
        Cell(67);
        Cell(68);
        Cell(69);
        Observer.Expect('c66', '1|T|No|[ ]|<P> </P>');
        Observer.Expect('c66+z', '2|TE|No|[ ]|<P> <z /></P>');
        Observer.Expect('c67', '0||No|[]|<P></P>');
        Observer.Expect('c67+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c68', '0||No|[]|<P></P>');
        Observer.Expect('c68+z', '1|E|No|[]|<P>\r\n  <z />\r\n</P>');
        Observer.Expect('c69', '1|E|No|[]|<P>\r\n  <d />\r\n</P>');
        Observer.Expect('c69+z', '2|EE|No|[]|<P>\r\n  <d />\r\n  <z />\r\n</P>');
        Observer.Verify();
    end;

    [Test]
    procedure Sibling()
    begin
        Cell(70);
        Cell(71);
        Cell(72);
        Cell(73);
        Cell(74);
        Cell(75);
        Cell(76);
        Cell(77);
        Cell(78);
        Cell(79);
        Observer.Expect('c70', '1|E|No|[]|<R>\r\n  <x />\r\n</R>');
        Observer.Expect('c71', '1|E|No|[]|<R>\r\n  <x />\r\n</R>');
        Observer.Expect('c72', '0||No|[]|<R></R>');
        Observer.Expect('c73', '1|E|No|[]|<R>\r\n  <x />\r\n</R>');
        Observer.Expect('c74', '2|EE|No|[]|<R>\r\n  <x />\r\n  <d />\r\n</R>');
        Observer.Expect('c75', '2|ET|No|[ ]|<R>\r\n  <x /> </R>');
        Observer.Expect('c76', '1|T|No|[z]|<R>z</R>');
        Observer.Expect('c77', '2|EE|No|[]|<R>\r\n  <d />\r\n  <x />\r\n</R>');
        Observer.Expect('c78', '1|E|No|[]|<R>\r\n  <d />\r\n</R>');
        Observer.Expect('c79', '1|E|No|[]|<R>\r\n  <x />\r\n</R>');
        Observer.Verify();
    end;

    [Test]
    procedure More1()
    begin
        Cell(80);
        Cell(81);
        Cell(82);
        Cell(83);
        Cell(84);
        Observer.Expect('c80', '1|E|No|[]|<R>\r\n  <y />\r\n</R>');
        Observer.Expect('c81', '2|TE|No|[a]|<R>a<x /></R>');
        Observer.Expect('c82', '0||Yes|[]|<R />');
        Observer.Expect('c83', '0||Yes|[]|<R />');
        Observer.Expect('c84', '0||Yes|[]|<R />');
        Observer.Verify();
    end;

    [Test]
    procedure More2()
    begin
        Cell(85);
        Cell(86);
        Cell(87);
        Cell(88);
        Cell(89);
        Observer.Expect('c85', '1|E|No|[]|<R>\r\n  <P></P>\r\n</R>');
        Observer.Expect('c86', '2|EE|No|[]|<R>\r\n  <P></P>\r\n  <P></P>\r\n</R>');
        Observer.Expect('c87', '1|E|No|[]|<q>\r\n  <P></P>\r\n</q>');
        Observer.Expect('c88', '0||No|[]|<q></q>');
        Observer.Expect('c89', '1|T|No|[ ]|<a> </a>');
        Observer.Verify();
    end;

    [Test]
    procedure More3()
    begin
        Cell(90);
        Cell(91);
        Cell(92);
        Cell(93);
        Cell(94);
        Observer.Expect('c90', '0||Yes|[]|<a />');
        Observer.Expect('c91', '0||Yes|[]|<a />');
        Observer.Expect('c92', '1|E|No|[]|<W>\r\n  <a></a>\r\n</W>');
        Observer.Expect('c93', '0||Yes|[]|<P />');
        Observer.Expect('c94', '0||No|[]|<P></P>');
        Observer.Verify();
    end;

    [Test]
    procedure More4()
    begin
        Cell(95);
        Cell(96);
        Cell(97);
        Cell(98);
        Cell(99);
        Observer.Expect('c95', '0||No|[]|<a x="1"></a>');
        Observer.Expect('c96', '0||No|[]|<a xmlns="u"></a>');
        Observer.Expect('c97', '0||No|[]|<p:a xmlns:p="u"></p:a>');
        Observer.Expect('c98', '0||No|[]|<a x="1"></a>');
        Observer.Expect('c99', '0||No|[]|<p:a xmlns:p="u"></p:a>');
        Observer.Verify();
    end;

    [Test]
    procedure Join()
    begin
        Cell(110);
        Cell(111);
        Cell(112);
        Cell(113);
        Cell(114);
        Cell(115);
        Cell(116);
        Observer.Expect('c110', '1|T|No|[ab]|<P>ab</P>');
        Observer.Expect('c110+z', '2|TE|No|[ab]|<P>ab<z /></P>');
        Observer.Expect('c111', '1|T|No|[ab]|<P>ab</P>');
        Observer.Expect('c111+z', '2|TE|No|[ab]|<P>ab<z /></P>');
        Observer.Expect('c112', '1|T|No|[ab]|<P>ab</P>');
        Observer.Expect('c112+z', '2|TE|No|[ab]|<P>ab<z /></P>');
        Observer.Expect('c113', '2|TT|No|[ab]|<P>ab</P>');
        Observer.Expect('c113+z', '3|TTE|No|[ab]|<P>ab<z /></P>');
        Observer.Expect('c114', '2|TT|No|[ab]|<P>ab</P>');
        Observer.Expect('c114+z', '3|TTE|No|[ab]|<P>ab<z /></P>');
        Observer.Expect('c115', '1|T|No|[ab]|<P>ab</P>');
        Observer.Expect('c115+z', '2|TE|No|[ab]|<P>ab<z /></P>');
        Observer.Expect('c116', '1|T|No|[ab]|<P>ab</P>');
        Observer.Expect('c116+z', '2|TE|No|[ab]|<P>ab<z /></P>');
        Observer.Verify();
    end;

    [Test]
    procedure Doc1()
    begin
        Cell(100);
        Cell(101);
        Cell(102);
        Cell(103);
        Cell(104);
        Cell(105);
        Cell(106);
        Cell(107);
        Cell(108);
        Cell(109);
        Observer.Expect('c100', '0||ERR The requested operation cannot be performed in this context.');
        Observer.Expect('c101', '0||ERR The requested operation cannot be performed in this context.');
        Observer.Expect('c102', '0||ERR The requested operation cannot be performed in this context.');
        Observer.Expect('c103', '1|E|<?xml version="1.0" encoding="utf-16"?>\r\n<c />');
        Observer.Expect('c104', '1|E|<?xml version="1.0" encoding="utf-16"?>\r\n<c />');
        Observer.Expect('c105', '1|E|<?xml version="1.0" encoding="utf-16"?>\r\n<c />');
        Observer.Expect('c106', '1|E|<?xml version="1.0" encoding="utf-16"?>\r\n<c />');
        Observer.Expect('c107', '1|E|<?xml version="1.0" encoding="utf-16"?>\r\n<d />');
        Observer.Expect('c108', '1|T|ERR The requested operation cannot be performed in this context.');
        Observer.Expect('c109', '1|E|<?xml version="1.0" encoding="utf-16"?>\r\n<c />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_ContentBeforeNamespace()
    begin
        Cell(17);
        Cell(18);
        Cell(19);
        Cell(20);
        Observer.Expect('c17', '1|T|No|[a]|<P>a</P>');
        Observer.Expect('c17+z', '2|TE|No|[a]|<P>a<z /></P>');
        Observer.Expect('c18', '0||No|[]|<P k="v"></P>');
        Observer.Expect('c18+z', '1|E|No|[]|<P k="v">\r\n  <z />\r\n</P>');
        Observer.Expect('c19', '1|E|No|[]|<P>\r\n  <c />\r\n</P>');
        Observer.Expect('c19+z', '2|EE|No|[]|<P>\r\n  <c />\r\n  <z />\r\n</P>');
        Observer.Expect('c20', '0||Yes|[]|<P k="v" />');
        Observer.Expect('c20+z', '1|E|No|[]|<P k="v">\r\n  <z />\r\n</P>');
        Observer.Verify();
    end;

    [Test]
    procedure ReadNested()
    var
        D: XmlDocument;
        R: XmlElement;
        N: XmlNode;
        T: Text;
        i: Integer;
        Src: array[6] of Text;
    begin
        Src[1] := '<a></a>';
        Src[2] := '<a/>';
        Src[3] := '<r><a></a></r>';
        Src[4] := '<r><a/></r>';
        Src[5] := '<r><s><a></a></s></r>';
        Src[6] := '<r><s><a/></s></r>';
        for i := 1 to 6 do begin
            XmlDocument.ReadFrom(Src[i], D);
            D.GetRoot(R);
            N := R.AsXmlNode();
            while N.AsXmlElement().GetChildElements().Count() > 0 do
                N.AsXmlElement().GetChildElements().Get(1, N);
            D.WriteTo(T);
            Observer.Observe('read' + Format(i), 'leafEmpty=' + Format(N.AsXmlElement().IsEmpty()) + '|rootEmpty=' + Format(R.IsEmpty()) + '|' + T);
        end;
        Observer.Expect('read1', 'leafEmpty=No|rootEmpty=No|<?xml version="1.0" encoding="utf-16"?>\r\n<a></a>');
        Observer.Expect('read2', 'leafEmpty=Yes|rootEmpty=Yes|<?xml version="1.0" encoding="utf-16"?>\r\n<a />');
        Observer.Expect('read3', 'leafEmpty=No|rootEmpty=No|<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a></a>\r\n</r>');
        Observer.Expect('read4', 'leafEmpty=Yes|rootEmpty=No|<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n</r>');
        Observer.Expect('read5', 'leafEmpty=No|rootEmpty=No|<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <s>\r\n    <a></a>\r\n  </s>\r\n</r>');
        Observer.Expect('read6', 'leafEmpty=Yes|rootEmpty=No|<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <s>\r\n    <a />\r\n  </s>\r\n</r>');
        Observer.Verify();
    end;
}
